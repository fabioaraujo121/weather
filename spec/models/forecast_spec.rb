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

end
