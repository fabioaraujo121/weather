require "ostruct"

class ForecastsController < ApplicationController
  def index
    @recent_searches = WeatherSearch.order(created_at: :desc).limit(5)
  end

  def show
    address = params[:address].to_s.strip

    if address.blank?
      @error = "Please enter an address or zip code"
      return render :index, status: :unprocessable_entity
    end

    # TODO: Implement geocoding and weather fetching
    # For now, return mock data to build the UI
    @location = { zip_code: "90210", city: "Beverly Hills", state: "CA" }
    @forecast = OpenStruct.new(
      current_temp: 72.5,
      feels_like: 70.0,
      high_temp: 78.0,
      low_temp: 65.0,
      humidity: 45,
      description: "Sunny",
      icon_code: "01d",
      extended_forecast: [
        { date: Date.today.to_s, high: 78, low: 65, description: "Sunny", icon_code: "01d" },
        { date: (Date.today + 1).to_s, high: 80, low: 66, description: "Clear", icon_code: "01d" },
        { date: (Date.today + 2).to_s, high: 75, low: 62, description: "Cloudy", icon_code: "03d" },
        { date: (Date.today + 3).to_s, high: 72, low: 60, description: "Rain", icon_code: "10d" },
        { date: (Date.today + 4).to_s, high: 74, low: 61, description: "Sunny", icon_code: "01d" }
      ],
      expires_at: 25.minutes.from_now,
      provider: "MockProvider"
    )
    @from_cache = false
  end
end
