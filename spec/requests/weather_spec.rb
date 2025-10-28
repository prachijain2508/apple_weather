require 'rails_helper'
require 'webmock/rspec'

RSpec.describe WeatherController, type: :request do
  describe 'GET /weather/show' do
    context 'with valid address' do
      before do
        allow(WeatherService).to receive(:fetch).and_return({
          current: 25,
          high: 30,
          low: 20,
          forecast: [{ date: Date.new(2025, 10, 27), min: 20, max: 30, description: 'Clear sky' }]
        })
      end

      it 'returns success' do
        get weather_path(address: 'New York')
        expect(response).to have_http_status(:success)
      end
    end

    context 'with blank address' do
      it 'redirects to root with alert' do
        get weather_path(address: '')
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('Please provide an address.')
      end
    end

    context 'when geocoding fails' do
      before do
        allow(WeatherService).to receive(:fetch).and_raise(WeatherService::GeocodingError.new('Address not found'))
      end

      it 'redirects with geocoding alert' do
        get weather_path(address: 'Nowhere')
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to include('Geocoding failed')
      end
    end

    context 'when API fails' do
      before do
        allow(WeatherService).to receive(:fetch).and_raise(WeatherService::ApiError.new('API error'))
      end

      it 'redirects with API alert' do
        get weather_path(address: 'New York')
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to include('Weather API failed')
      end
    end
  end

  describe 'POST /weather' do
    it 'redirects to show page successfully' do
      post weather_path, params: { address: 'London' }
      expect(response).to redirect_to(weather_path(address: 'London'))
    end
  end
end
