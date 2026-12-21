class Api::V1::LocationsController < ApplicationController
  before_action :set_location, only: [:show]

  def index
    render json: Location.all
  end

  def show
    spots = Spot.where(location_id: @location.id)
                .preload(:spot_seasons)
                .order(created_at: :desc)

    render json: {
      location: @location,
      spot: spots.map { |spot| SpotSerializer.new(spot).as_json },
      prefecture: Prefecture.all
    }
  end

  private

  def set_location
    @location = Location.find(params[:id])
  end
end
