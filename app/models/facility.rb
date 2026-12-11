class Facility < ApplicationRecord
  has_and_belongs_to_many :users
  has_many :items, dependent: :restrict_with_exception
  has_many :notifications, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
