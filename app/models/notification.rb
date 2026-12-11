class Notification < ApplicationRecord
  belongs_to :facility
  belongs_to :item
  belongs_to :user, optional: true

  validates :message, presence: true
end
