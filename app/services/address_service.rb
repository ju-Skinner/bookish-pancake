class AddressService
  class << self
    def call(address:)
      @result = Geocoder.search(address).first

      raise "Invalid address" unless @result
      {
        valid: true,
        zip: @result.postal_code
      }
    rescue => e
      {
        valid: false,
        message: e.message
      }
    end
  end
end
