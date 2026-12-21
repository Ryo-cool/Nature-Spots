require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe "PATCH /api/v1/users/:id" do
    it "本人はプロフィールを更新できること" do
      patch "/api/v1/users/#{user.id}",
            params: { name: "新しい名前", introduction: "更新後の自己紹介" },
            headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['user']).to include('id' => user.id, 'name' => '新しい名前')
      expect(user.reload.introduction).to eq("更新後の自己紹介")
    end

    it "他人のプロフィールは更新できないこと" do
      patch "/api/v1/users/#{other_user.id}",
            params: { name: "乗っ取り" },
            headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(other_user.reload.name).not_to eq("乗っ取り")
    end

    it "未認証の場合401を返すこと" do
      patch "/api/v1/users/#{user.id}", params: { name: "新しい名前" }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
