# Apple Weather (Ruby on Rails)

Apple Weather is a simple weather forecasting web application built with Ruby on Rails.  
It integrates with the OpenWeather API to provide real-time weather information for any city, including the current temperature, high and low values, and a 5-day forecast.

---

## Features

- Search weather by city name  
- Display current temperature, high/low, and weather description  
- Show a 5-day forecast (min/max temperature with conditions)  
- Organized with a clean, service-oriented architecture (`WeatherService`)  
- Includes RSpec test coverage for controllers and services  
- Uses WebMock to stub external API requests during testing  

---

## Tech Stack

- **Ruby:** 3.x  
- **Rails:** 7.x  
- **RSpec:** Testing framework  
- **WebMock:** Mocking external HTTP requests  
- **OpenWeatherMap API:** Weather data source  
- **Bootstrap/Tailwind (optional):** For basic styling  

---

## Setup Instructions

### 1. Clone the Repository
```bash
git clone https://github.com/prachijain2508/apple_weather.git
cd apple_weather
```

### Install dependencies
```bash
bundle install
```

### Set up environment variables
Create a `.env` file (or use Rails credentials) and add your OpenWeather API key:
```
OPENWEATHER_API_KEY=your_api_key
```
You can get your API key from [OpenWeather API](https://openweathermap.org/api)

### Run the server
```bash
rails s
```
Visit [http://localhost:3000](http://localhost:3000)

### (Optional) Run RSpec tests
```bash
bundle exec rspec
```

---

## Example Output

**Input:** `New York`

**Output:**
```
Current: 25°C
High: 30°C
Low: 20°C
Description: Clear sky
Forecast:
  - Mon, Oct 28: Min 19°C, Max 27°C, Sunny
  - Tue, Oct 29: Min 18°C, Max 26°C, Clouds
```