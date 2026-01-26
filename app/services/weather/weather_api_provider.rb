module Weather
  class WeatherApiProvider < BaseProvider
    BASE_URL = "https://api.weatherapi.com/v1"

    def available?
      api_key.present?
    end

    def fetch_forecast(zip_code:, lat: nil, lon: nil)
      raise ConfigurationError, "API key not configured" unless available?

      response = http_client.get("#{BASE_URL}/forecast.json") do |req|
        req.params = { key: api_key, q: "#{zip_code},US", days: 5, aqi: "no" }
      end

      normalize_response(response.body)
    rescue Faraday::Error => e
      handle_error(e)
    end

    private

    def api_key
      Rails.application.credentials.dig(:weather, :weatherapi_api_key)
    end

    def normalize_response(data)
      current = data["current"]
      days = data.dig("forecast", "forecastday") || []

      {
        current_temp: current["temp_f"],
        feels_like: current["feelslike_f"],
        high_temp: days.first&.dig("day", "maxtemp_f"),
        low_temp: days.first&.dig("day", "mintemp_f"),
        humidity: current["humidity"],
        description: current.dig("condition", "text"),
        icon_code: extract_icon(current.dig("condition", "icon")),
        extended_forecast: normalize_extended(days)
      }
    end

    def normalize_extended(days)
      days.map do |day|
        {
          date: day["date"],
          high: day.dig("day", "maxtemp_f"),
          low: day.dig("day", "mintemp_f"),
          description: day.dig("day", "condition", "text"),
          icon_code: extract_icon(day.dig("day", "condition", "icon"))
        }
      end
    end

    def extract_icon(url)
      return nil unless url
      url.split("/").last&.sub(".png", "")
    end
  end
end
