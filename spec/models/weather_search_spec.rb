require 'rails_helper'

RSpec.describe WeatherSearch, type: :model do
  describe ".recent" do
    it "returns searches in descending order" do
      old = create(:weather_search, created_at: 1.day.ago)
      new_search = create(:weather_search, created_at: 1.minute.ago)

      expect(WeatherSearch.recent.to_a).to eq([ new_search, old ])
    end
  end
end
