require './lib/portfolio.rb'
require './lib/stock.rb'

stockA = Stock.new('A', 111)
stockB = Stock.new('B', 222)

holdings = { stockA => 5, stockB => 7 }
allocations = { stockA => 0.5, stockB => 0.5 }
port = Portfolio.new(holdings: holdings, allocations: allocations)
puts port


reb = port.rebalance
puts '-'*60
reb.each do |k,v| puts "#{k}: #{v}" end