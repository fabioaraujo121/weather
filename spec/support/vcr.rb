require 'vcr'

VCR.configure do |config|
  config.cassette_library_dir = "spec/cassettes"
  config.hook_into :webmock
  config.ignore_localhost = true
  config.configure_rspec_metadata!
  config.filter_sensitive_data('<OPENWEATHER_KEY>') { Rails.application.credentials.dig(:weather, :openweathermap_api_key) }
  config.filter_sensitive_data('<WEATHERAPI_KEY>') { Rails.application.credentials.dig(:weather, :weatherapi_api_key) }
end
