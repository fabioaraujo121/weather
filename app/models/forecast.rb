class Forecast < ApplicationRecord
  validates :zip_code, presence: true
  validates :current_temp, presence: true

  scope :valid, -> { where("expires_at > ?", Time.current) }
  scope :for_zip, ->(zip) { where(zip_code: zip) }
  scope :current_for_zip, ->(zip) { valid.for_zip(zip).order(created_at: :desc) }

  def expired?
    expires_at <= Time.current
  end

  def time_until_expiry
    [ (expires_at - Time.current).to_i, 0 ].max
  end

  CacheResult = Struct.new(:forecast, :from_cache, :error, keyword_init: true) do
    def self.hit(forecast) = new(forecast: forecast, from_cache: true)
    def self.miss(forecast) = new(forecast: forecast, from_cache: false)
    def self.error(msg) = new(error: msg)

    def success? = forecast.present?
    def cached? = from_cache
  end

  def self.fetch_or_create(zip_code:, lat: nil, lon: nil, force_refresh: false)
    unless force_refresh
      cached = current_for_zip(zip_code).first
      return CacheResult.hit(cached) if cached
    end

    result = Weather::ProviderChain.fetch(zip_code: zip_code, lat: lat, lon: lon)

    if result.success?
      forecast = create_from_api(result.data, result.provider, zip_code)
      CacheResult.miss(forecast)
    else
      CacheResult.error(result.errors.join(", "))
    end
  end

  def self.create_from_api(data, provider, zip_code)
    create!(
      zip_code: zip_code,
      current_temp: data[:current_temp],
      feels_like: data[:feels_like],
      high_temp: data[:high_temp],
      low_temp: data[:low_temp],
      humidity: data[:humidity],
      description: data[:description],
      icon_code: data[:icon_code],
      extended_forecast: data[:extended_forecast] || [],
      provider: provider,
      fetched_at: Time.current,
      expires_at: 30.minutes.from_now
    )
  end
end
