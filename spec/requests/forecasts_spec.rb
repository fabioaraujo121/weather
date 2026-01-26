require 'rails_helper'

RSpec.describe "Forecasts", type: :request do
  before { host! "localhost" }

  describe "GET /" do
    it "renders index page" do
      get root_path
      expect(response).to have_http_status(:success)
    end

    it "shows recent searches" do
      create(:weather_search, city: "New York", state: "NY")
      get root_path
      expect(response.body).to include("New York")
    end
  end

  describe "GET /forecast" do
    before do
      allow(Weather::GeocoderService).to receive(:parse).and_return(
        Weather::Result.success(
          data: { zip_code: "90210", city: "Beverly Hills", state: "CA", lat: 34.09, lon: -118.40 },
          provider: "Geocoder"
        )
      )
    end

    it "returns cached forecast" do
      create(:forecast, zip_code: "90210", current_temp: 75.0)

      get forecast_path(address: "90210")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Cached")
    end

    it "fetches fresh data with refresh param" do
      create(:forecast, zip_code: "90210", current_temp: 75.0)

      allow(Weather::ProviderChain).to receive(:fetch).and_return(
        Weather::Result.success(
          data: {
            current_temp: 80.0, feels_like: 78.0, high_temp: 85.0, low_temp: 70.0,
            humidity: 50, description: "Sunny", icon_code: "01d", extended_forecast: []
          },
          provider: "OpenWeather"
        )
      )

      get forecast_path(address: "90210", refresh: "true")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Fresh")
    end
  end
end
