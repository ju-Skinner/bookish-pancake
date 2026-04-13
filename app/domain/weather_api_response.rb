class WeatherApiResponse
  attr_reader :current, :forecasts

  def initialize(current:, forecasts:)
    @current = current
    @forecasts = forecasts
  end
end
