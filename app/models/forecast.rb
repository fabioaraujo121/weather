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
end
