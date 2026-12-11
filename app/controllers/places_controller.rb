class PlacesController < ApplicationController
  def index
    @stamps = Facility.stamps
  end
end
