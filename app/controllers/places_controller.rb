class PlacesController < ApplicationController
  def index
    @places = Place.order(:id).group_by { |place| [place.area_en, place.area_zh] }
  end
end
