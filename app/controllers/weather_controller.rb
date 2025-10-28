class WeatherController < ApplicationController
  # Renders the form where the user can input an address
	def new
	end

  # Redirects to the 'show' action with the entered address as a parameter
	def create
		address = params.require(:address)
		redirect_to weather_path(address: address)
	end

  # Displays the weather information for a given address
	def show
		address = params[:address]
		if address.blank?
			redirect_to root_path, alert: 'Please provide an address.' and return
		end

		begin
		@result = WeatherService.fetch(address)
		rescue WeatherService::GeocodingError => e
			redirect_to root_path, alert: "Geocoding failed: #{e.message}" and return
		rescue WeatherService::ApiError => e
			redirect_to root_path, alert: "Weather API failed: #{e.message}" and return
		end
	end
end