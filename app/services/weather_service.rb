class WeatherService
    def initialize(client:)
      @client = client
    end

    def call(zip)
      Rails.cache.fetch(cache_key(zip), expires_in: 30.minutes) do
        api_response = @client.get_forecast(zip)

        forecasts = api_response.forecasts.map do |forecast_data|
          Forecast.new(
            date: forecast_data[:date],
            low_temp_f: forecast_data[:low_temp_f],
            high_temp_f: forecast_data[:high_temp_f],
            low_temp_c: forecast_data[:low_temp_c],
            high_temp_c: forecast_data[:high_temp_c]
          )
        end

        Weather.new(
          zip: zip,
          current_temp_f: api_response.current[:temp_f],
          current_temp_c: api_response.current[:temp_c],
          forecasts: forecasts
        )
      end
    end

    private

    def cache_key(zip)
      "weather:zip:#{zip}"
    end
end
