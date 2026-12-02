class Notification < ApplicationRecord
  belongs_to :facility
  belongs_to :item

  validates :message, presence: true
end
