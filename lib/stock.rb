# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'

class Stock
  attr_reader :symbol, :current_price

  def initialize(symbol, price)
    @symbol = symbol.to_s.upcase
    @current_price = price.to_d

    def to_s
      "Stock #{@symbol}"
    end
  end
end
