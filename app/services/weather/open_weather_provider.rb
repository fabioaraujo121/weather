module Weather
  class OpenWeatherProvider < BaseProvider
    BASE_URL = "https://api.openweathermap.org/data/2.5"

    def available?
      api_key.present?
    end

    def fetch_forecast(zip_code:, lat: nil, lon: nil)
      raise ConfigurationError, "API key not configured" unless available?

      current = fetch_current(zip_code)
      forecast = fetch_extended(zip_code)

      normalize_response(current, forecast)
    rescue Faraday::Error => e
      handle_error(e)
    end

    private

    def api_key
      Rails.application.credentials.dig(:weather, :openweathermap_api_key)
    end

    def fetch_current(zip_code)
      response = http_client.get("#{BASE_URL}/weather") do |req|
        req.params = { zip: "#{zip_code},US", appid: api_key, units: "imperial" }
      end
      response.body
    end

    def fetch_extended(zip_code)
      response = http_client.get("#{BASE_URL}/forecast") do |req|
        req.params = { zip: "#{zip_code},US", appid: api_key, units: "imperial" }
      end
      response.body
    end

    def normalize_response(current, forecast)
      {
        current_temp: current.dig("main", "temp"),
        feels_like: current.dig("main", "feels_like"),
        high_temp: current.dig("main", "temp_max"),
        low_temp: current.dig("main", "temp_min"),
        humidity: current.dig("main", "humidity"),
        description: current.dig("weather", 0, "description")&.titleize,
        icon_code: current.dig("weather", 0, "icon"),
        extended_forecast: normalize_extended(forecast)
      }
    end

    def normalize_extended(forecast)
      return [] unless forecast["list"]

      forecast["list"]
        .group_by { |item| Time.at(item["dt"]).to_date }
        .first(5)
        .map do |date, items|
          temps = items.map { |i| i.dig("main", "temp") }
          {
            date: date.to_s,
            high: temps.max,
            low: temps.min,
            description: items.first.dig("weather", 0, "description")&.titleize,
            icon_code: items.first.dig("weather", 0, "icon")
          }
        end
    end
  end
end
