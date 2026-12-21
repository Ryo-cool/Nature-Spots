require 'rails_helper'

RSpec.describe "Api::V1::Prefectures", type: :request do
  describe "GET /api/v1/prefectures" do
    it "都道府県一覧を取得できること" do
      get "/api/v1/prefectures"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(47)
      expect(json.first['attributes']).to include('id' => 1, 'name' => '北海道')
    end
  end

  describe "GET /api/v1/prefectures/:id" do
    let!(:tokyo_spot) { create(:spot, prefecture_id: 13, name: "高尾山") }
    let!(:osaka_spot) { create(:spot, prefecture_id: 27, name: "箕面の滝") }

    it "指定した都道府県のスポットだけを返すこと" do
      get "/api/v1/prefectures/13"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['prefecture']['attributes']).to include('id' => 13, 'name' => '東京都')
      expect(json['spot'].map { |spot| spot['id'] }).to eq([tokyo_spot.id])
      expect(json['spot'].first['photo']).to include('url')
      expect(json['spot'].map { |spot| spot['id'] }).not_to include(osaka_spot.id)
    end

    it "存在しない都道府県の場合404を返すこと" do
      get "/api/v1/prefectures/999"

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to include('error' => 'Prefecture not found')
    end
  end
end
