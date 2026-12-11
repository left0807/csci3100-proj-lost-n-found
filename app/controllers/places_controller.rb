class PlacesController < ApplicationController
  def index
    @stamps = Item.where(status: %w[available claim_pending]).includes(:facility).group_by(&:facility).map do |facility, items|
      {
        name: facility.name,
        count: items.size,
        latitude: items.sum(&:latitude) / items.size,
        longitude: items.sum(&:longitude) / items.size
      }
    end
  end
end
