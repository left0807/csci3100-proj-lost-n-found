class User < ApplicationRecord
  has_secure_password

  has_and_belongs_to_many :facilities
  has_many :items, dependent: :restrict_with_exception
  has_many :claims, dependent: :restrict_with_exception
  has_many :notifications, dependent: :destroy

  before_validation { self.email = email.to_s.downcase.strip }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: %w[staff student] }
  validate :facility_matches_role
  validate :cuhk_email, unless: :verified?

  def staff?
    role == "staff"
  end

  def staff_of?(facility)
    staff? && facility.present? && facility_ids.include?(facility.id)
  end

  private
    def facility_matches_role
      if staff? && facility_ids.blank?
        errors.add(:facility, "must be set for staff")
      elsif role == "student" && facility_ids.present?
        errors.add(:facility, "must be blank for a student")
      end
    end

    def cuhk_email
      return if email.match?(/\A[^@\s]+@(link\.cuhk\.edu\.hk|cuhk\.edu\.hk)\z/)

      errors.add(:email, "must be a CUHK address")
    end
end
