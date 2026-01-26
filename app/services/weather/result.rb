module Weather
  class Result
    attr_reader :data, :provider, :errors

    def initialize(success:, data: nil, provider: nil, errors: [])
      @success = success
      @data = data
      @provider = provider
      @errors = Array(errors)
    end

    def self.success(data:, provider:)
      new(success: true, data: data, provider: provider)
    end

    def self.failure(errors:)
      new(success: false, errors: errors)
    end

    def success? = @success
    def failure? = !@success
  end
end
