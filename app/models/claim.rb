class Claim < ApplicationRecord
  class NotAllowed < StandardError; end

  STATUSES = %w[open approved unsuccessful].freeze

  belongs_to :item
  belongs_to :user

  validates :email, :student_id, :evidence, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: STATUSES }

  def self.file!(item:, user:, email:, student_id:, evidence:)
    raise NotAllowed, "log in first" unless user
    raise NotAllowed, "this item cannot be claimed" unless item.claimable?

    transaction do
      claim = item.claims.create!(user:, email:, student_id:, evidence:, status: "open")
      item.update!(status: "claim_pending")
      claim
    end
  end
end
