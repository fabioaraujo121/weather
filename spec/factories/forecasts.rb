FactoryBot.define do
  factory :forecast do
    zip_code { Faker::Address.zip_code.first(5) }
    current_temp { rand(30.0..95.0).round(1) }
    feels_like { rand(30.0..95.0).round(1) }
    high_temp { rand(60.0..100.0).round(1) }
    low_temp { rand(20.0..60.0).round(1) }
    humidity { rand(20..90) }
    description { [ "Sunny", "Cloudy", "Rainy", "Clear" ].sample }
    icon_code { "01d" }
    extended_forecast { [] }
    provider { "OpenWeather" }
    fetched_at { Time.current }
    expires_at { 30.minutes.from_now }

    trait :expired do
      expires_at { 5.minutes.ago }
    end

    trait :with_extended do
      extended_forecast do
        5.times.map do |i|
          {
            date: (Date.today + i).to_s,
            high: rand(70..90),
            low: rand(50..65),
            description: "Clear",
            icon_code: "01d"
          }
        end
      end
    end
  end
end
