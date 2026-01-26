require 'rails_helper'

RSpec.describe Weather::ProviderChain do
  let(:zip_code) { "90210" }
  let(:mock_data) { { current_temp: 72, description: "Sunny" } }

  describe ".fetch" do
    it "returns data from primary provider" do
      primary = instance_double(Weather::OpenWeatherProvider,
        available?: true, provider_name: "OpenWeather")
      allow(primary).to receive(:fetch_forecast).and_return(mock_data)
      allow(Weather::OpenWeatherProvider).to receive(:new).and_return(primary)

      result = described_class.fetch(zip_code: zip_code)

      expect(result).to be_success
      expect(result.provider).to eq("OpenWeather")
    end

    it "falls back when primary fails" do
      primary = instance_double(Weather::OpenWeatherProvider,
        available?: true, provider_name: "OpenWeather")
      allow(primary).to receive(:fetch_forecast)
        .and_raise(Weather::BaseProvider::ProviderError, "API down")
      allow(Weather::OpenWeatherProvider).to receive(:new).and_return(primary)

      fallback = instance_double(Weather::WeatherApiProvider,
        available?: true, provider_name: "WeatherApi")
      allow(fallback).to receive(:fetch_forecast).and_return(mock_data)
      allow(Weather::WeatherApiProvider).to receive(:new).and_return(fallback)

      result = described_class.fetch(zip_code: zip_code)

      expect(result).to be_success
      expect(result.provider).to eq("WeatherApi")
    end
  end
end
