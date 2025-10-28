require 'net/http'
require 'json'

class WeatherService
  class GeocodingError < StandardError; end
  class ApiError < StandardError; end

  OPENWEATHER_API_KEY = ENV['OPENWEATHER_API_KEY']

  def self.fetch(address)
    cache_key = "weather_forecast_#{address.downcase.strip}"

    cached_data = Rails.cache.read(cache_key)
    if cached_data.present?
      return cached_data.merge(from_cache: true)
    end

    coords = geocode_address(address)
    lat = coords[:lat]
    lon = coords[:lon]

    # Fetch current + forecast (5-day) data
    weather_data = fetch_weather(lat, lon)

    {
      current: weather_data.dig('main', 'temp'),
      high: weather_data.dig('main', 'temp_max'),
      low: weather_data.dig('main', 'temp_min'),
      description: weather_data.dig('weather', 0, 'description'),
      forecast: fetch_extended_forecast(lat, lon)
    }
  end

  private

  def self.geocode_address(address)
    url = URI("https://api.openweathermap.org/geo/1.0/direct?q=#{URI.encode_www_form_component(address)}&limit=1&appid=#{OPENWEATHER_API_KEY}")
    res = Net::HTTP.get_response(url)
    raise GeocodingError, "Failed to fetch geocoding data" unless res.is_a?(Net::HTTPSuccess)

    data = JSON.parse(res.body)
    raise GeocodingError, "No location found" if data.empty?

    { lat: data.first['lat'], lon: data.first['lon'] }
  end

  def self.fetch_weather(lat, lon)
    url = URI("https://api.openweathermap.org/data/2.5/weather?lat=#{lat}&lon=#{lon}&appid=#{OPENWEATHER_API_KEY}&units=metric")
    res = Net::HTTP.get_response(url)
    raise ApiError, "Weather API failed" unless res.is_a?(Net::HTTPSuccess)

    JSON.parse(res.body)
  end

  def self.fetch_extended_forecast(lat, lon)
    url = URI("https://api.openweathermap.org/data/2.5/forecast?lat=#{lat}&lon=#{lon}&appid=#{OPENWEATHER_API_KEY}&units=metric")
    res = Net::HTTP.get_response(url)
    return [] unless res.is_a?(Net::HTTPSuccess)

    data = JSON.parse(res.body)

    # Group by day, average temp per day (simplified forecast)
    data['list']
      .group_by { |entry| Date.parse(entry['dt_txt']) }
      .map do |date, entries|
        temps = entries.map { |e| e.dig('main', 'temp') }
        {
          date: Date.parse(date.to_s),
          min: temps.min,
          max: temps.max,
          description: entries.first.dig('weather', 0, 'description')
        }
      end.first(5) # next 5 days
  end
end
