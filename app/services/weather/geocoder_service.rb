module Weather
  class GeocoderService
    ZIP_REGEX = /\b(\d{5})(?:-\d{4})?\b/

    def self.parse(address)
      new.parse(address)
    end

    def parse(address)
      address = address.to_s.strip
      return Result.failure(errors: "Address cannot be blank") if address.blank?

      if address.match?(/^\d{5}(-\d{4})?$/)
        return geocode_zip(address.first(5))
      end

      if (match = address.match(ZIP_REGEX))
        return geocode_zip(match[1])
      end

      geocode_address(address)
    end

    private

    def geocode_zip(zip_code)
      results = Geocoder.search("#{zip_code}, USA")
      result = results.first

      if result
        Result.success(
          data: {
            zip_code: zip_code,
            city: result.city,
            state: result.state_code,
            lat: result.latitude,
            lon: result.longitude
          },
          provider: "Geocoder"
        )
      else
        Result.failure(errors: "Could not find location for zip code: #{zip_code}")
      end
    rescue Geocoder::Error => e
      Result.failure(errors: "Geocoding failed: #{e.message}")
    end

    def geocode_address(address)
      results = Geocoder.search(address)
      result = results.first

      if result
        zip = result.postal_code&.first(5)
        return Result.failure(errors: "Could not determine zip code for this address") unless zip

        Result.success(
          data: {
            zip_code: zip,
            city: result.city,
            state: result.state_code,
            lat: result.latitude,
            lon: result.longitude
          },
          provider: "Geocoder"
        )
      else
        Result.failure(errors: "Could not find location: #{address}")
      end
    rescue Geocoder::Error => e
      Result.failure(errors: "Geocoding failed: #{e.message}")
    end
  end
end
