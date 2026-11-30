class Facility < ApplicationRecord
  has_many :users, dependent: :restrict_with_exception
  has_many :items, dependent: :restrict_with_exception

  validates :name, presence: true, uniqueness: true
end
