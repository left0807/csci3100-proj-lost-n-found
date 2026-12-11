class PlacesController < ApplicationController
  def index
    counts = Item.where(status: %w[available claim_pending]).group(:facility_id).count
    @stamps = Facility.where(id: counts.keys).where.not(latitude: nil).where.not(longitude: nil).map do |facility|
      {
        label: facility.option_label,
        code: facility.code.presence,
        count: counts[facility.id],
        latitude: facility.latitude.to_s("F"),
        longitude: facility.longitude.to_s("F"),
        items_path: items_path(facility_id: facility.id)
      }
    end
  end
end
