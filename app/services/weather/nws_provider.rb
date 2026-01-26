module Weather
  class NwsProvider < BaseProvider
    BASE_URL = "https://api.weather.gov"

    def available?
      true # No API key required
    end

    def fetch_forecast(zip_code:, lat: nil, lon: nil)
      raise ProviderError, "NWS requires coordinates (lat/lon)" unless lat && lon

      points = fetch_points(lat, lon)
      forecast_url = points.dig("properties", "forecast")
      raise ProviderError, "Could not get forecast URL" unless forecast_url

      forecast = fetch_forecast_data(forecast_url)
      normalize_response(forecast)
    rescue Faraday::Error => e
      handle_error(e)
    end

    private

    def nws_client
      @nws_client ||= Faraday.new do |f|
        f.options.timeout = 10
        f.headers["User-Agent"] = "(weather-forecast-app, contact@example.com)"
        f.response :json
        f.response :raise_error
      end
    end

    def fetch_points(lat, lon)
      response = nws_client.get("#{BASE_URL}/points/#{lat.round(4)},#{lon.round(4)}")
      response.body
    end

    def fetch_forecast_data(url)
      response = nws_client.get(url)
      response.body
    end

    def normalize_response(data)
      periods = data.dig("properties", "periods") || []
      current = periods.first || {}

      {
        current_temp: current["temperature"],
        feels_like: current["temperature"],
        high_temp: find_temp(periods, daytime: true),
        low_temp: find_temp(periods, daytime: false),
        humidity: extract_humidity(current["detailedForecast"]),
        description: current["shortForecast"],
        icon_code: extract_icon(current["icon"]),
        extended_forecast: build_extended(periods)
      }
    end

    def find_temp(periods, daytime:)
      periods.find { |p| p["isDaytime"] == daytime }&.dig("temperature")
    end

    def extract_humidity(text)
      return nil unless text
      match = text.match(/humidity[^\d]*(\d+)/i)
      match ? match[1].to_i : nil
    end

    def extract_icon(url)
      return nil unless url
      url.split("/").last(2).join("_")
    end

    def build_extended(periods)
      periods.first(10).each_slice(2).map do |day, night|
        {
          date: Date.parse(day["startTime"]).to_s,
          high: day["temperature"],
          low: night&.dig("temperature"),
          description: day["shortForecast"],
          icon_code: extract_icon(day["icon"])
        }
      end.first(5)
    end
  end
end
