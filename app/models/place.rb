class Place < ApplicationRecord
  before_validation { self.code = code.presence }

  validates :area_zh, :area_en, :name_en, presence: true
end
