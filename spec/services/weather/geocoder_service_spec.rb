require 'rails_helper'

RSpec.describe Weather::GeocoderService do
  describe ".parse" do
    it "looks up a zip code" do
      allow(Geocoder).to receive(:search).with("90210, USA").and_return([
        double(city: "Beverly Hills", state_code: "CA", postal_code: "90210",
               latitude: 34.09, longitude: -118.40)
      ])

      result = described_class.parse("90210")

      expect(result).to be_success
      expect(result.data[:zip_code]).to eq("90210")
      expect(result.data[:city]).to eq("Beverly Hills")
    end

    it "geocodes address without zip" do
      allow(Geocoder).to receive(:search).with("Beverly Hills, CA").and_return([
        double(city: "Beverly Hills", state_code: "CA", postal_code: "90210",
               latitude: 34.09, longitude: -118.40)
      ])

      result = described_class.parse("Beverly Hills, CA")

      expect(result).to be_success
      expect(result.data[:zip_code]).to eq("90210")
    end
  end
end
