module ForecastsHelper
  def weather_emoji(icon_code)
    return "?" unless icon_code

    case icon_code.to_s
    when /01/ then "sun"
    when /02/ then "cloud-sun"
    when /03/, /04/ then "cloud"
    when /09/ then "cloud-rain"
    when /10/ then "cloud-rain-heavy"
    when /11/ then "cloud-lightning"
    when /13/ then "snow"
    when /50/ then "cloud-haze"
    else "thermometer"
    end
  end
end
