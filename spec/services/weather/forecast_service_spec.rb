require 'rails_helper'

RSpec.describe Weather::ForecastService do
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

      result = described_class.fetch_or_create(zip_code: zip_code)

      expect(result).to be_success
      expect(result).to be_cached
      expect(result.forecast).to eq(cached)
    end

    it "fetches fresh data when cache expired" do
      create(:forecast, :expired, zip_code: zip_code)
      allow(Weather::ProviderChain).to receive(:fetch).and_return(
        Weather::Result.success(data: api_data, provider: "OpenWeather")
      )

      result = described_class.fetch_or_create(zip_code: zip_code)

      expect(result).to be_success
      expect(result).not_to be_cached
    end

    it "bypasses cache when force_refresh is true" do
      create(:forecast, zip_code: zip_code)
      allow(Weather::ProviderChain).to receive(:fetch).and_return(
        Weather::Result.success(data: api_data, provider: "OpenWeather")
      )

      result = described_class.fetch_or_create(zip_code: zip_code, force_refresh: true)

      expect(result).not_to be_cached
    end
  end
end
