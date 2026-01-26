Geocoder.configure(
  lookup: :nominatim,
  nominatim: {
    host: "nominatim.openstreetmap.org",
    use_https: true
  },
  http_headers: {
    "User-Agent" => "WeatherApp/1.0 (weather-forecast-app)"
  },
  timeout: 10,
  units: :mi,
  cache: Rails.cache,
  cache_prefix: "geocoder:"
)
