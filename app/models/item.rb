class Item < ApplicationRecord
  class Denied < StandardError; end

  STATUSES = %w[available claim_pending collected].freeze

  belongs_to :facility
  belongs_to :user
  has_one_attached :photo

  before_validation { self.status = "available" if status.blank? }

  validates :description, :category, :found_place, :found_on, presence: true
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }
  validates :status, inclusion: { in: STATUSES }
  validate :photo_required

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

  private
    def photo_required
      errors.add(:photo, "can't be blank") unless photo.attached?
    end
end
