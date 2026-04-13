class WeatherController < ApplicationController
  def index
  end

  def show
    zip = params[:id]
    cache_key = weather_cache_key(zip)

    @result = Rails.cache.read(cache_key)

    unless @result
      @result = weather_service.call(zip)
      Rails.cache.write(cache_key, @result, expires_in: 30.minutes)
    end
  end

  def create
    address_query = params[:address]
    address_result = AddressService.call(address: address_query)

    Rails.logger.info "#### WeatherController#create - address_result: #{address_result.inspect}" if Rails.env.development?

    if address_result[:valid]
      zip = address_result[:zip]
      cache_key = weather_cache_key(zip)

      # Cache only weather data by zip (shared across users)
      unless Rails.cache.exist?(cache_key)
        @result = weather_service.call(zip)
        Rails.cache.write(cache_key, @result, expires_in: 30.minutes)
      end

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
