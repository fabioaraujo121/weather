class GeocodeController < ApplicationController
  def reverse
    lat = params[:lat].to_f
    lon = params[:lon].to_f

    if lat.zero? || lon.zero?
      return render json: { error: "Invalid coordinates" }, status: :bad_request
    end

    results = Geocoder.search([ lat, lon ])
    result = results.first

    if result
      render json: {
        formatted_address: [ result.city, result.state_code, result.postal_code ].compact.join(", "),
        zip_code: result.postal_code,
        city: result.city,
        state: result.state_code
      }
    else
      render json: { error: "Could not determine location" }, status: :not_found
    end
  end
end
