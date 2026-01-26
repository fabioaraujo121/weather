module Weather
  class BaseProvider
    ProviderError = Class.new(StandardError)
    RateLimitError = Class.new(ProviderError)
    NotFoundError = Class.new(ProviderError)
    ConfigurationError = Class.new(ProviderError)

    def available?
      raise NotImplementedError, "#{self.class} must implement #available?"
    end

    def fetch_forecast(zip_code:, lat: nil, lon: nil)
      raise NotImplementedError, "#{self.class} must implement #fetch_forecast"
    end

    def provider_name
      self.class.name.demodulize.sub("Provider", "")
    end

    protected

    def http_client
      @http_client ||= Faraday.new do |f|
        f.options.timeout = 10
        f.options.open_timeout = 5
        f.response :json
        f.response :raise_error
      end
    end

    def handle_error(error)
      case error
      when Faraday::ResourceNotFound
        raise NotFoundError, "Location not found"
      when Faraday::TooManyRequestsError
        raise RateLimitError, "Rate limit exceeded"
      when Faraday::TimeoutError
        raise ProviderError, "Request timed out"
      else
        raise ProviderError, error.message
      end
    end
  end
end
