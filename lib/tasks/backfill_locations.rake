# 既存の外食投稿のうち、緯度・経度がないものに位置情報を追加するタスク
# 実行例:
#   bin/rails posts:backfill_locations            # 本当に保存する
#   DRY_RUN=1 bin/rails posts:backfill_locations  # お試し（保存しない）
namespace :posts do
  desc "緯度・経度がない外食投稿に、住所から位置情報を追加する"
  task backfill_locations: :environment do
    dry_run = ENV["DRY_RUN"] == "1"

    # 対象：外食 かつ 緯度か経度が空の投稿
    targets = Post.eat_out.where("latitude IS NULL OR longitude IS NULL")
    puts "対象: #{targets.count}件#{dry_run ? '（お試しモード：保存しません）' : ''}"

    success_ids = []
    skipped_ids = [] # 住所がないので取得しなかった投稿
    failed_ids  = [] # 住所はあるが、取得できなかった投稿

    # find_each は1000件ずつ読み込むので、件数が多くてもメモリを使いすぎない
    targets.find_each do |post|
      if post.address.blank?
        skipped_ids << post.id
        next
      end

      post.geocode # 「都道府県＋住所」から緯度・経度を取得（まだ保存はされない）

      if post.latitude.present? && post.longitude.present?
        # update_columns はバリデーションやコールバックを通さず、その列だけを書き換える
        # （古い投稿が今のバリデーションに引っかかっても止まらない／updated_at も変わらない）
        # rubocop:disable Rails/SkipsModelValidations
        post.update_columns(latitude: post.latitude, longitude: post.longitude) unless dry_run
        # rubocop:enable Rails/SkipsModelValidations
        success_ids << post.id
      else
        failed_ids << post.id
      end

      sleep 0.2 # Google APIへ連続でリクエストしすぎないよう少し待つ
    rescue StandardError => e
      # 1件のエラーで全体が止まらないようにし、原因はSentryに送る
      failed_ids << post.id
      Sentry.capture_exception(e)
    end

    puts "成功: #{success_ids.size}件"
    puts "スキップ（住所なし）: #{skipped_ids.size}件 #{skipped_ids.inspect}"
    puts "失敗: #{failed_ids.size}件 #{failed_ids.inspect}"
  end
end
