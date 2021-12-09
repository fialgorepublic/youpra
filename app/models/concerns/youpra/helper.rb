module Youpra
  module Helper

    def change_number_scale(value, scale: 2)
      "#{"%.#{scale}f" % value}"
    end
  end
end