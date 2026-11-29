# config/initializers/geocoder.rb
Geocoder.configure(
  lookup: :google,
  api_key: ENV["GOOGLE_GEOCODING_API_KEY"],
  language: :ja,
  timeout: 3,          # Google側が遅くても保存全体が止まらないように
  use_https: true
)
