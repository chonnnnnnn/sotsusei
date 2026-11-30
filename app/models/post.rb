class Post < ApplicationRecord
  belongs_to :user
  has_one_attached :image

  geocoded_by :full_address

  POST_TYPE_LABELS = { eat_out: "外食", purchase: "購入品" }.freeze
  GENRE_LABELS = { japanese: "和食", western: "洋食", chinese: "中華", cafe: "カフェ", product: "購入品", other: "その他" }.freeze
  REPEAT_INTENTION_LABELS = { yes: "リピ確定", undecided: "検討中", no: "次は別の" }.freeze

  PREFECTURES = %w[
    北海道
    青森県 岩手県 宮城県 秋田県 山形県 福島県
    茨城県 栃木県 群馬県 埼玉県 千葉県 東京都 神奈川県
    新潟県 富山県 石川県 福井県 山梨県 長野県
    岐阜県 静岡県 愛知県 三重県
    滋賀県 京都府 大阪府 兵庫県 奈良県 和歌山県
    鳥取県 島根県 岡山県 広島県 山口県
    徳島県 香川県 愛媛県 高知県
    福岡県 佐賀県 長崎県 熊本県 大分県 宮崎県 鹿児島県
    沖縄県
  ].freeze

  enum :post_type, POST_TYPE_LABELS.keys.index_with(&:to_s)
  enum :genre, GENRE_LABELS.keys.index_with(&:to_s)
  enum :repeat_intention, REPEAT_INTENTION_LABELS.keys.index_with(&:to_s)

  validates :post_type, presence: true
  validates :name, presence: true
  validates :date, presence: true
  validates :genre, presence: true, if: :eat_out?
  validates :repeat_intention, presence: true
  validates :prefecture, presence: true, inclusion: { in: PREFECTURES }, if: :eat_out?
  validates :address, length: { maximum: 255 }

  before_validation :clear_location, unless: :eat_out?
  after_validation :update_coordinates, if: :geocode_target_changed?

  def post_type_label
    POST_TYPE_LABELS[post_type&.to_sym]
  end

  def genre_label
    GENRE_LABELS[genre&.to_sym]
  end

  def repeat_intention_label
    REPEAT_INTENTION_LABELS[repeat_intention&.to_sym]
  end

  def full_address
    [ prefecture, address ].compact_blank.join
  end

  private

  # 購入品では位置情報を保存しない
  def clear_location
    self.address = self.latitude = self.longitude = self.place_id = nil
  end

  def geocode_target_changed?
    # 店舗検索で選んだ場合は、Googleが返した座標をそのまま使う
    return false if place_id.present?

    will_save_change_to_address? || will_save_change_to_prefecture?
  end

  def update_coordinates
    # 住所を消したときや取得に失敗したときに、古い座標が残らないよう一度クリアする
    self.latitude = self.longitude = nil
    return if address.blank?

    geocode
  rescue Geocoder::Error, Timeout::Error, SocketError, Errno::ECONNREFUSED => e
    # 通信やAPIのエラーなら投稿は保存し、原因だけSentryに記録する
    # （プログラムのミスは握りつぶさず、エラーとして表に出す）
    Sentry.capture_exception(e)
  end
end
