class Forecast
    attr_reader :date, :low_temp_f, :high_temp_f, :low_temp_c, :high_temp_c

    def initialize(date:, low_temp_f:, high_temp_f:, low_temp_c:, high_temp_c:)
        @date = date
        @low_temp_f = low_temp_f
        @high_temp_f = high_temp_f
        @low_temp_c = low_temp_c
        @high_temp_c = high_temp_c
    end
end
