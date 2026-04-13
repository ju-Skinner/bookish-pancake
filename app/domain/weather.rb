class Weather
  attr_reader :zip, :current_temp_f, :current_temp_c, :forecasts

  def initialize(zip:, current_temp_f:, current_temp_c:, forecasts:)
    @zip = zip
    @current_temp_f = current_temp_f
    @current_temp_c = current_temp_c
    @forecasts = forecasts
  end
end
