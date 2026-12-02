require "rails_helper"

RSpec.describe "Maps" do
  let(:user) { User.create!(email: "user@example.com", password: "password123", username: "tester") }

  describe "GET /map" do
    context "未ログインのとき" do
      it "ログイン画面にリダイレクトされる" do
        get map_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context "ログイン済みのとき" do
      before { sign_in user }

      it "マップ画面が表示される" do
        get map_path
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
