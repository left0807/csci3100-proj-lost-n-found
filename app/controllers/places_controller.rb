class PlacesController < ApplicationController
  def index
    @stamps = Item.where(status: %w[available claim_pending]).includes(:facility).group_by(&:facility).map do |facility, items|
      {
        name: facility.name,
        code: facility.code.presence,
        name_zh: facility.name_zh.presence,
        count: items.size,
        latitude: items.sum(&:latitude) / items.size,
        longitude: items.sum(&:longitude) / items.size,
        items_path: items_path(facility_id: facility.id)
      }
    end
  end
end
