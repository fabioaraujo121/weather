Rails.application.routes.draw do
  root "forecasts#index"

  get "forecast", to: "forecasts#show", as: :forecast
  get "geocode/reverse", to: "geocode#reverse"

  # Health check for load balancers and uptime monitors
  get "up" => "rails/health#show", as: :rails_health_check
end
