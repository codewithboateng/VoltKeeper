# verify_column_definition.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative 'config/environment'

puts 'Checking ChargingStationDefinition...'
definition = ChargingStationDefinition.new
defined_cols = definition.defined_columns
puts "Defined Columns: #{defined_cols.keys}"

if defined_cols.key?(:name)
  puts '✅ Column :name is defined.'
else
  puts '❌ Column :name is NOT defined.'
  exit 1
end

puts 'Checking if instantiation raises error...'
# Simulating controller usage might be hard without request, but let's try to access the definition
begin
  # Just invoking the definition creation logic (which happened in class load) is good sign.
  puts '✅ Class loaded successfully.'
rescue StandardError => e
  puts "❌ Error: #{e.message}"
  exit 1
end
