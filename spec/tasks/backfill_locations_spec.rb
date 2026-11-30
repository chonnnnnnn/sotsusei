require "rails_helper"
require "rake"

RSpec.describe "posts:backfill_locations", type: :task do
  before do
    Rails.application.load_tasks unless Rake::Task.task_defined?("posts:backfill_locations")
  end

  after { Rake::Task["posts:backfill_locations"].reenable }

  let(:user) { User.create!(email: "user@example.com", password: "password123", username: "tester") }

  def create_eat_out_post(address: nil)
    post = user.posts.create!(
      post_type: "eat_out", name: "テスト食堂", date: Date.current,
      prefecture: "東京都", genre: "japanese", repeat_intention: "yes", address: address
    )
    # 古いデータを再現するため、保存後に緯度・経度だけ空にする
    # rubocop:disable Rails/SkipsModelValidations
    post.update_columns(latitude: nil, longitude: nil)
    # rubocop:enable Rails/SkipsModelValidations
    post
  end

  it "住所ありの投稿は座標が入る" do
    post = create_eat_out_post(address: "東京都千代田区丸の内1-9-1")

    Rake::Task["posts:backfill_locations"].invoke

    expect(post.reload.latitude).to be_within(0.000001).of(35.681236)
  end

  it "住所なしの投稿は座標が空のまま" do
    post = create_eat_out_post

    Rake::Task["posts:backfill_locations"].invoke

    expect(post.reload.latitude).to be_nil
  end

  it "購入品は対象外で座標が空のまま" do
    purchase_post = user.posts.create!(
      post_type: "purchase", name: "テスト商品", date: Date.current, repeat_intention: "yes"
    )

    Rake::Task["posts:backfill_locations"].invoke

    expect(purchase_post.reload.latitude).to be_nil
  end
end
