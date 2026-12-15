# frozen_string_literal: true

require 'pry'
require 'minitest/autorun'
require_relative '../lib/stock'
require_relative '../lib/portfolio'

class PortfolioTest < Minitest::Test
  def setup
    @meta = Stock.new('META', 100.0)
    @aapl = Stock.new('AAPL', 250.0)
  end

  def test_rebalance_buys_and_sells_correctly
    # Current: $500 META (50%) + $500 AAPL (50%) = $1,000 total
    # Target:  40% META ($400) + 60% AAPL ($600)
    portfolio = Portfolio.new(
      holdings: { @meta => 5, @aapl => 2 },
      allocations: { @meta => 0.4, @aapl => 0.6 }
    )

    trades = portfolio.rebalance

    assert_equal 2, trades.size
    assert_equal trades[@meta], { status: 'sell', shares: 1.0, amount: 100.0 }
    assert_equal trades[@aapl], { status: 'buy', shares: 0.4, amount: 100.0 }
  end

  def test_already_balanced_portfolio_indicates_it_properly
    portfolio = Portfolio.new(
      holdings: { @meta => 4, @aapl => 2.4 }, # $400 META + $600 AAPL
      allocations: { @meta => 0.4, @aapl => 0.6 }
    )
    assert_equal 'hold', portfolio.rebalance.values.map{|x| x[:status]}.uniq.first
  end

  def test_sells_entire_position_if_not_in_target_allocations
    google = Stock.new('GOOGLE', 150.0)
    portfolio = Portfolio.new(
      holdings: { @meta => 5, google => 2 }, # $500 META + $300 GOOGLE = $800
      allocations: { @meta => 1.0 }
    )

    trades = portfolio.rebalance

    assert_equal trades[google], { status: 'sell', shares: 2.0, amount: 300.0 }
    assert_equal trades[@meta], { status: 'buy', shares: 3.0, amount: 300.0 }
  end

  def test_raises_error_when_allocations_do_not_sum_to_one
    assert_raises(ArgumentError) do
      Portfolio.new(
        holdings: { @meta => 5 },
        allocations: { @meta => 0.5, @aapl => 0.3 }
      )
    end
  end
end
