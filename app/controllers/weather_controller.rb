class WeatherController < ApplicationController
  def index
  end

  def show
    zip = params[:id]
    cache_key = weather_cache_key(zip)

    @cached = Rails.cache.exist?(cache_key)
    @result = Rails.cache.read(cache_key)

    unless @result
      @result = weather_service.call(zip)
      Rails.cache.write(cache_key, @result, expires_in: 30.minutes)
      @cached = false
    end
  end

  def create
    address_query = params[:address]
    address_result = AddressService.call(address: address_query)

    if address_result[:valid]
      zip = address_result[:zip]
      redirect_to weather_path(zip)
    else
      flash[:alert] = "Address validation failed: #{address_result[:message]}"
      redirect_to root_path
    end
  rescue => e
    flash[:alert] = "Error: #{e.message}"
    redirect_to root_path
  end


  private

  def weather_service
    WeatherService.new(client: WeatherApiClient.new)
  end

  def weather_cache_key(zip)
    "weather:zip:#{zip}"
  end
end
