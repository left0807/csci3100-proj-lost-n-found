class Item < ApplicationRecord
  class Denied < StandardError; end
  class NotAllowed < StandardError; end

  STATUSES = %w[available claim_pending collected].freeze

  belongs_to :facility
  belongs_to :user
  has_many :claims, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_one_attached :photo

  before_validation do
    self.status = "available" if status.blank?
    self.owner_student_id = owner_student_id.to_s.strip.presence
  end

  validates :description, :category, :found_place, :found_on, presence: true
  validates :owner_student_id, format: { with: Claim::STUDENT_ID_FORMAT, message: "must be a 10-digit integer" }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }
  validate :photo_required

  def self.filter(query)
    relation = includes(:facility).order(found_on: :desc, id: :desc)
    if query[:keyword].present?
      keyword = "%#{sanitize_sql_like(query[:keyword].to_s)}%"
      relation = relation.where(
        "description ILIKE :keyword OR found_place ILIKE :keyword OR category ILIKE :keyword",
        keyword: keyword
      )
    end
    relation = relation.where(facility_id: query[:facility_id]) if query[:facility_id].present?
    relation = relation.where(category: query[:category]) if query[:category].present?
    relation = relation.where(status: query[:status]) if query[:status].present?
    relation
  end

  def label_status
    status.tr("_", " ")
  end

  def collected?
    status == "collected"
  end

  def public_owner_name
    owner_name.to_s.split(/\s+/).reject(&:empty?).map { |part| part[0] }.join(" ")
  end

  def public_owner_student_id
    value = owner_student_id.to_s
    return "" if value.empty?
    return value if value.length <= 4

    "#{value[0, 2]}#{'*' * (value.length - 4)}#{value[-2, 2]}"
  end

  def claimable?
    status.in?(%w[available claim_pending]) && !window_closed?
  end

  def window_closed?
    claim_window_ends_at.present? && claim_window_ends_at <= Time.current
  end

  def set_claim_window_end!(ends_at)
    update!(claim_window_ends_at: ends_at)
  end

  def end_claim_window_now!
    raise NotAllowed, "only an item with a name can end the window at once" if owner_name.blank?

    update!(claim_window_ends_at: Time.current)
  end

  def may_approve?(staff, claim)
    staff&.staff_of?(facility) &&
      claim.status == "open" &&
      !collected? &&
      claims.approved.where.not(id: claim.id).none?
  end

  def may_collect?(staff)
    staff&.staff_of?(facility) && claims.approved.exists? && !collected?
  end

  def collect!(staff)
    raise Denied unless staff&.staff_of?(facility)
    raise NotAllowed, collection_refusal unless may_collect?(staff)

    update!(status: "collected")
  end

  private
    def collection_refusal
      return "approve a claim before collection" unless claims.approved.exists?

      "already collected"
    end

    def photo_required
      errors.add(:photo, "can't be blank") unless photo.attached?
    end
end
