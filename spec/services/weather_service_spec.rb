require "rails_helper"

RSpec.describe WeatherService do
  let(:client) { instance_double(WeatherApiClient) }
  subject { described_class.new(client: client) }

  it "builds a weather object" do
    allow(client).to receive(:get_forecast).and_return(
      WeatherApiResponse.new(
        current: { temp_f: 70.0, temp_c: 21.1 },
        forecasts: [
          { date: "2024-06-01", low_temp_f: 60.0, high_temp_f: 80.0, low_temp_c: 15.6, high_temp_c: 26.7 }
        ]
      )
    )

    Rails.cache.clear

    result = subject.call("12345")

    expect(result.zip).to eql("12345")
    expect(result.current_temp_f).to eql(70.0)
    expect(result.current_temp_c).to eql(21.1)
    expect(result.forecasts.length).to eql(1)
    expect(result.forecasts.first.date).to eql("2024-06-01")
    expect(result.forecasts.first.low_temp_f).to eql(60.0)
  end

  it "caches weather data by zip with Rails.cache" do
    Rails.cache.clear

    expect(client).to receive(:get_forecast).once.and_return(
      WeatherApiResponse.new(
        current: { temp_f: 70.0, temp_c: 21.1 },
        forecasts: [
          { date: "2024-06-01", low_temp_f: 60.0, high_temp_f: 80.0, low_temp_c: 15.6, high_temp_c: 26.7 }
        ]
      )
    )

    first_result = subject.call("12345")
    second_result = subject.call("12345")

    expect(first_result.zip).to eql(second_result.zip)
    expect(Rails.cache.exist?("weather:zip:12345")).to be_truthy
  end
end
