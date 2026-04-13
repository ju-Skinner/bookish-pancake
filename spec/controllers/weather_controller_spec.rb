require "rails_helper"

RSpec.describe WeatherController, type: :controller do
  describe "GET #index" do
    it "returns http success" do
      get :index
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET #show" do
    it "fetches weather for the given zip code" do
      weather_service = instance_double(WeatherService)
      weather_result = instance_double(Weather)

      allow(WeatherService).to receive(:new).and_return(weather_service)
      allow(weather_service).to receive(:call).with("12345").and_return(weather_result)

      get :show, params: { id: "12345" }

      expect(weather_service).to have_received(:call).with("12345")
      expect(assigns(:result)).to eq(weather_result)
      expect(response).to have_http_status(:success)
    end

    it "reads weather from cache and does not call the service" do
      Rails.cache.clear
      weather_result = Weather.new(
        zip: "12345",
        current_temp_f: 70.0,
        current_temp_c: 21.1,
        forecasts: []
      )

      Rails.cache.write("weather:zip:12345", weather_result, expires_in: 30.minutes)
      allow(WeatherService).to receive(:new)

      get :show, params: { id: "12345" }

      expect(assigns(:result).zip).to eq("12345")
      expect(assigns(:result).current_temp_f).to eq(70.0)
      expect(WeatherService).not_to have_received(:new)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST #create" do
    context "when address is valid" do
      before do
        allow(AddressService).to receive(:call)
          .with(address: "123 Main St, Anytown, USA")
          .and_return({ valid: true, address: "123 Main St, Anytown, USA", zip: "12345", corrected_address?: false })
      end

      it "caches weather data by zip" do
        weather_service = instance_double(WeatherService)
        weather_result = Weather.new(zip: "12345", current_temp_f: 70.0, current_temp_c: 21.1, forecasts: [])

        allow(WeatherService).to receive(:new).and_return(weather_service)
        allow(weather_service).to receive(:call).with("12345").and_return(weather_result)

        post :create, params: { address: "123 Main St, Anytown, USA" }

        cached = Rails.cache.read("weather:zip:12345")
        expect(cached.zip).to eq("12345")
        expect(cached.current_temp_f).to eq(70.0)
      end

      it "redirects to weather show with zip code" do
        allow(WeatherService).to receive(:new).and_return(instance_double(WeatherService, call: instance_double(Weather)))

        post :create, params: { address: "123 Main St, Anytown, USA" }

        expect(response).to redirect_to(weather_path("12345"))
      end

      it "skips weather service call if already cached" do
        Rails.cache.clear
        cached_weather = Weather.new(zip: "12345", current_temp_f: 60.0, current_temp_c: 15.5, forecasts: [])
        Rails.cache.write("weather:zip:12345", cached_weather, expires_in: 30.minutes)

        allow(WeatherService).to receive(:new)

        post :create, params: { address: "123 Main St, Anytown, USA" }

        expect(WeatherService).not_to have_received(:new)
        expect(response).to redirect_to(weather_path("12345"))
      end
    end

    context "when address is invalid" do
      before do
        allow(AddressService).to receive(:call)
          .with(address: "invalid address")
          .and_return({ valid: false, message: "Address not found" })
      end

      it "redirects to root with error message" do
        post :create, params: { address: "invalid address" }

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to include("Address validation failed")
      end
    end
  end
end
