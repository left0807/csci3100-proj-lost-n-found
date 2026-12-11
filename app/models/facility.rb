class Facility < ApplicationRecord
  has_and_belongs_to_many :users
  has_many :items, dependent: :restrict_with_exception
  has_many :notifications, dependent: :destroy

  attribute :area_en, :string, default: ""
  attribute :area_zh, :string, default: ""
  attribute :name_zh, :string, default: ""

  validates :name, presence: true, uniqueness: { scope: :area_en }
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true

  def option_label
    [ code, name, name_zh.presence ].compact.join(" ")
  end

  def group_label
    [ area_en, area_zh ].compact_blank.join(" ").presence || "Other"
  end

  def self.grouped_choices(facilities = order(:id))
    facilities.group_by(&:group_label).map { |label, rows| [ label, rows.map { |facility| [ facility.option_label, facility.id ] } ] }
  end
end
