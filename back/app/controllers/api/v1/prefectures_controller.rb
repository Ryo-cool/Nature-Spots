class Api::V1::PrefecturesController < ApplicationController
  before_action :set_prefecture, only: [:show]

  def index
    render json: Prefecture.all
  end

  def show
    spots = Spot.where(prefecture_id: @prefecture.id)
                .preload(:spot_seasons)
                .order(created_at: :desc)

    render json: {
      prefecture: @prefecture,
      spot: spots.map { |spot| SpotSerializer.new(spot).as_json }
    }
  end

  private

  def set_prefecture
    @prefecture = Prefecture.find(params[:id])
  end
end
