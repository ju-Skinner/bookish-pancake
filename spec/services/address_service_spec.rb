require "rails_helper"

RSpec.describe AddressService do
  before(:all) do
    Geocoder.configure(lookup: :test)

    Geocoder::Lookup::Test.add_stub(
      "1600 Amphitheatre Parkway, Mountain View, CA", [
        {
          "latitude" => 37.4224764,
          "longitude" => -122.0842499,
          "address" => "1600 Amphitheatre Parkway, Mountain View, CA 94043, USA",
          "state" => "California",
          "state_code" => "CA",
          "country" => "United States",
          "country_code" => "US",
          "postal_code" => "94043"
        }
      ]
    )

    Geocoder::Lookup::Test.add_stub(
      "This is not a real address", []
    )
  end

  describe ".call" do
    it "returns valid address with zip code for a valid address" do
      result = AddressService.call(address: "1600 Amphitheatre Parkway, Mountain View, CA")

      expect(result[:valid]).to be true
      expect(result[:zip]).to eq("94043")
    end

    it "returns invalid result for an invalid address" do
      result = AddressService.call(address: "This is not a real address")

      expect(result[:valid]).to be false
      expect(result[:message]).to eq("Invalid address")
    end

    it "handles exceptions gracefully" do
      allow(Geocoder).to receive(:search).and_raise(StandardError.new("Geocoding service error"))

      result = AddressService.call(address: "1600 Amphitheatre Parkway, Mountain View, CA")

      expect(result[:valid]).to be false
      expect(result[:message]).to eq("Geocoding service error")
    end
  end
end
