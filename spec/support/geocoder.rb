# テスト中は本物のGoogle APIを呼ばず、スタブの結果を返す
Geocoder.configure(lookup: :test, ip_lookup: :test)

RSpec.configure do |config|
  config.before do
    # テストごとにスタブを初期化し、どの住所でも東京駅の座標を返すようにする
    Geocoder::Lookup::Test.reset
    Geocoder::Lookup::Test.set_default_stub(
      [ { "coordinates" => [ 35.681236, 139.767125 ] } ]
    )
  end
end
