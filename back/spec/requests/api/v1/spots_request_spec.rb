require 'rails_helper'

RSpec.describe "Api::V1::Spots", type: :request do
  let(:user) { create(:user) }
  let(:spot) { create(:spot, user: user) }
  let(:headers) { auth_headers(user) }

  describe "GET /api/v1/spots" do
    before do
      create_list(:spot, 3)
    end

    it "スポット一覧を取得できること" do
      get "/api/v1/spots"
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['spots'].size).to eq(3)
      expect(json['prefectures']).to be_present
      expect(json['locations']).to be_present
      expect(json['pagination']).to include(
        'current_page' => 1,
        'per_page' => 20,
        'total_count' => 3,
        'total_pages' => 1
      )
      expect(json['spots'].first.keys).to include(
        'id', 'name', 'introduction', 'photo', 'address',
        'longitude', 'latitude', 'prefecture', 'prefecture_id',
        'location', 'location_id', 'seasons', 'created_at', 'updated_at'
      )
    end

    it "page/per_page でページネーションできること" do
      get "/api/v1/spots", params: { page: 2, per_page: 2 }
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['spots'].size).to eq(1)
      expect(json['pagination']).to include(
        'current_page' => 2,
        'per_page' => 2,
        'total_count' => 3,
        'total_pages' => 2
      )
    end
  end

  describe "GET /api/v1/spots/:id" do
    let!(:review) { create(:review, spot: spot, user: user, rating: 4, wentday: '5') }
    let!(:like) { create(:like, review: review) }

    it "特定のスポットを取得できること" do
      get "/api/v1/spots/#{spot.id}"
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['spot']).to include(
        'id' => spot.id,
        'name' => spot.name,
        'prefecture_id' => spot.prefecture_id,
        'location_id' => spot.location_id
      )
      expect(json['spot']['photo']).to include('url')

      expect(json['spot']['reviews']).to be_an(Array)
      first_review = json['spot']['reviews'].first
      expect(first_review).to include(
        'id' => review.id,
        'title' => review.title,
        'text' => review.text,
        'rating' => review.rating,
        'wentday' => review.wentday
      )
      expect(first_review['image']).to include('url')
      expect(first_review['user']).to include('id' => review.user.id, 'name' => review.user.name)
      expect(first_review['likes']).to be_an(Array)
      expect(first_review['likes'].first).to include('user_id' => like.user_id)

      expect(json['review']).to eq(json['spot']['reviews'])
      expect(json['prefecture']['attributes']['name']).to eq(Prefecture.find(spot.prefecture_id).name)
      expect(json['location']['attributes']['name']).to eq(Location.find(spot.location_id).name)
      expect(json['reviews_count']).to eq(spot.reviews.count)

      average_rating = (spot.reviews.sum(:rating).to_f / spot.reviews.count).round(1)
      expect(json['average_rating']).to eq(average_rating)
      expect(json['favuser']).to be_nil
    end

    it "存在しないスポットの場合404を返すこと" do
      get "/api/v1/spots/999999"
      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to include('error' => 'Spot not found')
    end
  end

  describe "POST /api/v1/spots" do
    let(:valid_params) do
      {
        name: "新しいスポット",
        address: "東京都新宿区テスト1-1-1",
        introduction: "新しいスポットの説明",
        prefecture_id: 13,
        location_id: 1,
        season_ids: [1, 3],
        photo: fixture_file_upload(Rails.root.join('spec/fixtures/test_image.jpg'), 'image/jpeg')
      }
    end

    context "認証済みユーザーの場合" do
      it "スポットを作成できること" do
        expect {
          post "/api/v1/spots", params: valid_params, headers: headers
        }.to change(Spot, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['spot']['seasons'].map { |s| s['id'] }).to match_array([1, 3])
      end

      it "無効な season_ids の場合422を返すこと (SPOT-R04)" do
        expect {
          post "/api/v1/spots", params: valid_params.merge(season_ids: [99]), headers: headers
        }.not_to change(Spot, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['errors']).to be_present
      end

      it "必須項目不足の場合422を返すこと (SPOT-R01)" do
        expect {
          post "/api/v1/spots", params: valid_params.merge(name: "あ"), headers: headers
        }.not_to change(Spot, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['errors']).to be_present
      end
    end

    context "未認証ユーザーの場合" do
      it "401を返すこと (SPOT-R06)" do
        post "/api/v1/spots", params: valid_params
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /api/v1/spots/:id" do
    let(:other_user) { create(:user) }
    let(:other_headers) { auth_headers(other_user) }

    context "所有者の場合" do
      it "スポットを更新できること (SPOT-R06)" do
        patch "/api/v1/spots/#{spot.id}",
              params: { name: "更新後スポット", season_ids: [2, 4] },
              headers: headers

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['spot']['name']).to eq("更新後スポット")
        expect(json['spot']['seasons'].map { |s| s['id'] }).to match_array([2, 4])
      end

      it "無効な season_ids の場合422を返すこと (SPOT-R04)" do
        patch "/api/v1/spots/#{spot.id}",
              params: { season_ids: [999] },
              headers: headers

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to be_present
      end
    end

    context "所有者以外の認証済みユーザーの場合" do
      it "403を返すこと (SPOT-R06)" do
        patch "/api/v1/spots/#{spot.id}",
              params: { name: "不正更新スポット" },
              headers: other_headers

        expect(response).to have_http_status(:forbidden)
        expect(JSON.parse(response.body)).to include('status' => 'forbidden')
        expect(spot.reload.name).not_to eq("不正更新スポット")
      end
    end

    context "未認証ユーザーの場合" do
      it "401を返すこと (SPOT-R06)" do
        patch "/api/v1/spots/#{spot.id}", params: { name: "未認証更新" }
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /api/v1/spots/:id" do
    let!(:target_spot) { create(:spot, :with_season, season_id: 1, user: user) }
    let(:other_user) { create(:user) }
    let(:other_headers) { auth_headers(other_user) }

    context "所有者の場合" do
      it "スポットと関連する spot_seasons を削除できること (SPOT-R06)" do
        expect {
          delete "/api/v1/spots/#{target_spot.id}", headers: headers
        }.to change(Spot, :count).by(-1).and change(SpotSeason, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end
    end

    context "所有者以外の認証済みユーザーの場合" do
      it "403を返し削除されないこと (SPOT-R06)" do
        expect {
          delete "/api/v1/spots/#{target_spot.id}", headers: other_headers
        }.not_to change(Spot, :count)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "未認証ユーザーの場合" do
      it "401を返し削除されないこと (SPOT-R06)" do
        expect {
          delete "/api/v1/spots/#{target_spot.id}"
        }.not_to change(Spot, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /api/v1/spots/ranking" do
    let!(:popular_spot) { create(:spot, user: user) }

    before do
      Rails.cache.clear
      create_list(:review, 2, spot: popular_spot, user: user, rating: 5)
    end

    it "レビュー数順ランキングの契約形式で返すこと (SPOT-R08)" do
      get "/api/v1/spots/ranking"
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['spots']).to be_an(Array)
      expect(json['spots'].first).to include(
        'id' => popular_spot.id,
        'review_count' => 2,
        'average_rating' => 5.0
      )
    end
  end

  describe "GET /api/v1/spots/seasonal" do
    let!(:spring_spot) { create(:spot, :with_season, season_id: 1, user: user) }
    let!(:summer_spot) { create(:spot, :with_season, season_id: 2, user: user) }

    it "指定された季節のスポットのみを返すこと" do
      get "/api/v1/spots/seasonal", params: { season: 'spring' }
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['season']['key']).to eq('spring')
      expect(json['spots'].map { |s| s['id'] }).to contain_exactly(spring_spot.id)
      expect(json['spots'].first['seasons']).to be_an(Array)
      expect(json['spots'].first['seasons'].first['key']).to eq('spring')
    end

    it "季節未指定の場合は現在月の季節を返すこと" do
      travel_to Date.new(2026, 7, 15) do
        get "/api/v1/spots/seasonal"
        expect(response).to have_http_status(:ok)

        json = JSON.parse(response.body)
        expect(json['season']['key']).to eq('summer')
        expect(json['spots'].map { |s| s['id'] }).to contain_exactly(summer_spot.id)
      end
    end

    it "無効な季節が指定された場合は422を返すこと" do
      get "/api/v1/spots/seasonal", params: { season: 'invalid' }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors']).to be_present
    end
  end
end
