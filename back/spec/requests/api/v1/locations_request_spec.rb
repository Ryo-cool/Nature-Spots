require 'rails_helper'

RSpec.describe "Api::V1::Locations", type: :request do
  describe "GET /api/v1/locations" do
    it "ジャンル一覧を取得できること" do
      get "/api/v1/locations"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(6)
      expect(json.first['attributes']).to include('id' => 1, 'name' => '海')
    end
  end

  describe "GET /api/v1/locations/:id" do
    let!(:sea_spot) { create(:spot, location_id: 1, name: "湘南の海") }
    let!(:mountain_spot) { create(:spot, location_id: 2, name: "高尾山") }

    it "指定したジャンルのスポットだけを返すこと" do
      get "/api/v1/locations/1"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['location']['attributes']).to include('id' => 1, 'name' => '海')
      expect(json['spot'].map { |spot| spot['id'] }).to eq([sea_spot.id])
      expect(json['spot'].first['photo']).to include('url')
      expect(json['prefecture']).to be_present
      expect(json['spot'].map { |spot| spot['id'] }).not_to include(mountain_spot.id)
    end

    it "存在しないジャンルの場合404を返すこと" do
      get "/api/v1/locations/999"

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to include('error' => 'Location not found')
    end
  end
end
