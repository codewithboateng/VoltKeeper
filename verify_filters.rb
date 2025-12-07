# verify_filters.rb
require_relative 'config/environment'

puts 'ChargingStationDefinition filters:'
definition = ChargingStationDefinition.new
begin
  puts definition.defined_filters.inspect
rescue StandardError => e
  puts "Error accessing defined_filters: #{e.message}"
end

puts "\nChecking if search is enabled:"
# Plutonium might have a search config
puts definition.respond_to?(:search_enabled?) ? definition.search_enabled? : 'Unknown'

# Inspect if there are any other relevant methods
puts "\nSearching for filter/search related methods:"
puts definition.public_methods.grep(/search|filter|query/)
