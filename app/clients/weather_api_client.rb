class WeatherApiClient
    BASE_URL = "http://api.weatherapi.com/v1/forecast.json"

    def get_forecast(zip, days: 5)
      response = Faraday.get(BASE_URL,  {
        key: ENV["WEATHER_API_KEY"],
        q: zip,
        days: days,
      })

      data = JSON.parse(response.body, symbolize_names: true)

      WeatherApiResponse.new(
        current: {
          temp_f: data[:current][:temp_f],
          temp_c: data[:current][:temp_c]
        },
        forecasts: data[:forecast][:forecastday].map do |day|
          {
            date: day[:date],
            low_temp_f: day[:day][:mintemp_f],
            high_temp_f: day[:day][:maxtemp_f],
            low_temp_c: day[:day][:mintemp_c],
            high_temp_c: day[:day][:maxtemp_c]
          }
        end

      )
    end
end
