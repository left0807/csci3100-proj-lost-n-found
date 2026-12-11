class PlacesController < ApplicationController
  def index
    @stamps = Item.where(status: %w[available claim_pending]).includes(:facility).group_by(&:facility).map do |facility, items|
      {
        label: facility.option_label,
        code: facility.code.presence,
        count: items.size,
        latitude: items.sum(&:latitude) / items.size,
        longitude: items.sum(&:longitude) / items.size,
        items_path: items_path(facility_id: facility.id)
      }
    end
  end
end
