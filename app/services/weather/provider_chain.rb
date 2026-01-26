module Weather
  class ProviderChain
    PROVIDERS = [
      OpenWeatherProvider,
      WeatherApiProvider,
      NwsProvider
    ].freeze

    def self.fetch(zip_code:, lat: nil, lon: nil)
      new.fetch(zip_code: zip_code, lat: lat, lon: lon)
    end

    def fetch(zip_code:, lat: nil, lon: nil)
      errors = []

      PROVIDERS.each do |provider_class|
        provider = provider_class.new

        unless provider.available?
          errors << "#{provider.provider_name}: not configured"
          next
        end

        begin
          data = provider.fetch_forecast(zip_code: zip_code, lat: lat, lon: lon)
          Rails.logger.info "Fetched weather from #{provider.provider_name}"
          return Result.success(data: data, provider: provider.provider_name)
        rescue BaseProvider::ProviderError => e
          errors << "#{provider.provider_name}: #{e.message}"
          Rails.logger.warn "#{provider.provider_name} failed: #{e.message}"
        end
      end

      Result.failure(errors: errors)
    end
  end
end
