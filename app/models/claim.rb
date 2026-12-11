class Claim < ApplicationRecord
  class NotAllowed < StandardError; end

  STATUSES = %w[open approved unsuccessful].freeze
  STUDENT_ID_FORMAT = /\A\d{10}\z/

  belongs_to :item
  belongs_to :user

  scope :approved, -> { where(status: "approved") }

  before_validation { self.student_id = student_id.to_s.strip }

  validates :email, :student_id, :evidence, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :student_id, format: { with: STUDENT_ID_FORMAT, message: "must be a 10-digit integer" }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }

  def self.file!(item:, user:, email:, student_id:, evidence:)
    raise NotAllowed, "log in first" unless user
    raise NotAllowed, "this item cannot be claimed" unless item.claimable?

    transaction do
      claim = item.claims.create!(user:, email:, student_id:, evidence:, status: "open")
      item.update!(status: "claim_pending")
      # ponytail: in-app notice. Add email if staff are not looking at this site.
      message = item.claims.count > 1 ? "Further claim on item ##{item.id}" : "Claim on item ##{item.id}"
      Notification.create!(facility: item.facility, item: item, message: message)
      claim
    end
  end

  def approve!(staff)
    raise Item::Denied unless staff&.staff_of?(item.facility)
    raise NotAllowed, approval_refusal unless item.may_approve?(staff, self)

    transaction do
      item.claims.where.not(id: id).update_all(status: "unsuccessful", updated_at: Time.current)
      update!(status: "approved")
      Notification.create!(
        facility: item.facility,
        item: item,
        user: user,
        message: "Your claim was approved. Please collect item ##{item.id}"
      )
    end
  end

  private
    def approval_refusal
      return "collected items cannot change claims" if item.collected?
      return "another claim already succeeded" if item.claims.approved.where.not(id: id).exists?

      "only an open claim can be approved"
    end
end
