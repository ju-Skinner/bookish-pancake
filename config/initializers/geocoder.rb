Geocoder.configure(
  lookup: :geoapify,
  api_key: ENV["GEOAPIFY_API_KEY"],

  cache: Rails.cache,
  cache_options: {
    expires_in: 30.minutes,
    prefix: "geocoder:"
  }
)
