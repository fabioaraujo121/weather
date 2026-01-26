require 'rails_helper'

RSpec.describe ForecastsHelper, type: :helper do
  describe "#weather_emoji" do
    it "maps common weather codes" do
      expect(helper.weather_emoji("01d")).to eq("sun")
      expect(helper.weather_emoji("10d")).to eq("cloud-rain-heavy")
      expect(helper.weather_emoji("unknown")).to eq("thermometer")
    end

    it "handles nil" do
      expect(helper.weather_emoji(nil)).to eq("?")
    end
  end
end
