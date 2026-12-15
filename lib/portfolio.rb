# frozen_string_literal: true

require 'pry'
require 'bigdecimal'
require 'bigdecimal/util'

class Portfolio
  # holdings: Hash mapping Stock => Numeric (quantity of shares owned)
  # allocations: Hash mapping Stock => Numeric (target weight, e.g., 0.4 for 40%)
  def initialize(holdings: {}, allocations: {})
    validate_allocations!(allocations)
    @holdings = holdings.transform_values(&:to_d)
    @allocations = allocations.transform_values(&:to_d)
  end

  def to_s
    output = ["Stock | Current holdings | Indiv. Price | Allocations"]
    max_length = all_stocks.max{|x| x.symbol.length}
    all_stocks.each do |stock|
      output << "#{stock} | #{@holdings[stock].to_f} | #{stock.current_price.to_f} | #{@allocations[stock].to_f*100}%"
    end
    output.join("\n")
  end

  def all_stocks
    @all_stocks ||= (@holdings.keys + @allocations.keys).uniq
  end

  def total_value
    total = 0
    @holdings.each do |stock, shares|
      total += stock.current_price * shares
    end
    total
  end

  # Returns a list of recommended trades to match target allocations
  def rebalance
    current_total = total_value
    return if current_total.zero?

    output = {}
    all_stocks.each do |stock|
      # current total for the amount of that stock we hold
      holding_total = stock.current_price * @holdings.fetch(stock, 0)
      # destined total according to the stock allocation percentage
      allocation_total = current_total * @allocations.fetch(stock, 0)


      diff = allocation_total - holding_total

      output[stock] = {}
      if diff.zero?
        output[stock] = { status: 'hold' }
        next
      end

      new_shares = diff/stock.current_price

      # if the allocation total it's more than the current total, 
      # then we need to buy more to match that value
      output[stock] = {
        status: diff.positive? ? 'buy' : 'sell',
        shares: new_shares.abs.to_f,
        amount: diff.abs.to_f
      }
    end

    output
  end

  private

  def validate_allocations!(allocations)
    return if allocations.empty?

    total_weight = allocations.values.sum(0.to_d, &:to_d)
    raise ArgumentError, 'Target allocations must sum to 1.0 (100%)' unless total_weight == 1.0.to_d
  end
end
