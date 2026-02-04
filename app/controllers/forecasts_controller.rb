class ForecastsController < ApplicationController
  def index
    @recent_searches = WeatherSearch.recent.limit(5)
  end

  def show
    address = params[:address].to_s.strip
    force_refresh = params[:refresh] == "true"

    if address.blank?
      @error = "Please enter an address or zip code"
      return render :index, status: :unprocessable_entity
    end

    # Geocode the address
    geocode_result = Weather::GeocoderService.parse(address)

    unless geocode_result.success?
      @error = geocode_result.errors.first
      return render :index, status: :unprocessable_entity
    end

    @location = geocode_result.data

    # Fetch or retrieve cached forecast
    cache_result = Weather::ForecastService.fetch_or_create(
      zip_code: @location[:zip_code],
      lat: @location[:lat],
      lon: @location[:lon],
      force_refresh: force_refresh
    )

    if cache_result.success?
      log_search(address, @location, cache_result)
      @forecast = cache_result.forecast
      @from_cache = cache_result.cached?

      respond_to do |format|
        format.html
        format.turbo_stream { render turbo_stream: turbo_stream.replace("forecast_result", partial: "forecasts/forecast_card", locals: { forecast: @forecast, location: @location, from_cache: @from_cache }) }
      end
    else
      @error = cache_result.error
      render :index, status: :unprocessable_entity
    end
  end

  private

  def log_search(address, location, cache_result)
    WeatherSearch.create(
      original_address: address,
      zip_code: location[:zip_code],
      city: location[:city],
      state: location[:state],
      provider_used: cache_result.forecast.provider,
      from_cache: cache_result.cached?
    )
  end
end
