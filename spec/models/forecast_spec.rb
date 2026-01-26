require 'rails_helper'

RSpec.describe Forecast, type: :model do
  describe ".current_for_zip" do
    it "returns valid forecasts for zip, most recent first" do
      old = create(:forecast, zip_code: "90210", created_at: 1.hour.ago)
      new_forecast = create(:forecast, zip_code: "90210", created_at: 1.minute.ago)
      create(:forecast, :expired, zip_code: "90210")
      create(:forecast, zip_code: "10001")

      result = Forecast.current_for_zip("90210")

      expect(result.to_a).to eq([ new_forecast, old ])
    end
  end

  describe ".fetch_or_create" do
    let(:zip_code) { "90210" }
    let(:api_data) do
      {
        current_temp: 72.0,
        feels_like: 70.0,
        high_temp: 78.0,
        low_temp: 65.0,
        humidity: 45,
        description: "Sunny",
        icon_code: "01d",
        extended_forecast: []
      }
    end

    it "returns cached forecast when valid cache exists" do
      cached = create(:forecast, zip_code: zip_code)
      expect(Weather::ProviderChain).not_to receive(:fetch)

      result = Forecast.fetch_or_create(zip_code: zip_code)

      expect(result).to be_success
      expect(result).to be_cached
      expect(result.forecast).to eq(cached)
    end

    it "fetches fresh data when cache expired" do
      create(:forecast, :expired, zip_code: zip_code)
      allow(Weather::ProviderChain).to receive(:fetch).and_return(
        Weather::Result.success(data: api_data, provider: "OpenWeather")
      )

      result = Forecast.fetch_or_create(zip_code: zip_code)

      expect(result).to be_success
      expect(result).not_to be_cached
    end

    it "bypasses cache when force_refresh is true" do
      create(:forecast, zip_code: zip_code)
      allow(Weather::ProviderChain).to receive(:fetch).and_return(
        Weather::Result.success(data: api_data, provider: "OpenWeather")
      )

      result = Forecast.fetch_or_create(zip_code: zip_code, force_refresh: true)

      expect(result).not_to be_cached
    end
  end
end
