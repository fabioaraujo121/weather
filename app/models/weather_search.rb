class WeatherSearch < ApplicationRecord
  validates :original_address, presence: true
  validates :zip_code, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
