# spec/services/weather_service_spec.rb
require 'rails_helper'
require 'webmock/rspec'

RSpec.describe WeatherService, type: :service do
  before do
    # Stub OpenWeather Geocoding API
    stub_request(:get, %r{api\.openweathermap\.org/geo/1\.0/direct})
      .to_return(
        status: 200,
        body: [
          { 'lat' => 40.7128, 'lon' => -74.0060 }
        ].to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    # Stub OpenWeather Current Weather API
    stub_request(:get, %r{api\.openweathermap\.org/data/2\.5/weather})
      .to_return(
        status: 200,
        body: {
          main: { temp: 25, temp_max: 30, temp_min: 20 },
          weather: [{ description: 'clear sky' }]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    # Stub OpenWeather 5-Day Forecast API
    stub_request(:get, %r{api\.openweathermap\.org/data/2\.5/forecast})
      .to_return(
        status: 200,
        body: {
          list: [
            {
              dt_txt: '2025-10-27 12:00:00',
              main: { temp: 25 },
              weather: [{ description: 'sunny' }]
            }
          ]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  describe '.fetch' do
    it 'returns weather with current temp, high, low, and forecast' do
      result = WeatherService.fetch('New York')

      expect(result[:current]).to eq(25)
      expect(result[:high]).to eq(30)
      expect(result[:low]).to eq(20)
      expect(result[:description]).to eq('clear sky')
      expect(result[:forecast]).to be_an(Array)
      expect(result[:forecast].first[:description]).to eq('sunny')
    end

    it 'raises GeocodingError if address not found' do
      stub_request(:get, %r{api\.openweathermap\.org/geo/1\.0/direct})
        .to_return(status: 200, body: [].to_json)

      expect { WeatherService.fetch('InvalidCity') }.to raise_error(WeatherService::GeocodingError)
    end

    it 'raises ApiError if weathe   r API fails' do
      stub_request(:get, %r{api\.openweathermap\.org/data/2\.5/weather})
        .to_return(status: 500, body: 'Internal Server Error')

      expect { WeatherService.fetch('New York') }.to raise_error(WeatherService::ApiError)
    end
  end
end
