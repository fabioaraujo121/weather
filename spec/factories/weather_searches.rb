FactoryBot.define do
  factory :weather_search do
    original_address { Faker::Address.full_address }
    zip_code { Faker::Address.zip_code.first(5) }
    city { Faker::Address.city }
    state { Faker::Address.state_abbr }
    country { "US" }
    provider_used { "OpenWeather" }
    from_cache { false }
  end
end
