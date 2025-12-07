# inspect_definition.rb
require_relative 'config/environment'

puts 'ChargingStationDefinition instance:'
# Definition likely initialized without args
definition = ChargingStationDefinition.new

puts "\nDefined Fields (keys):"
begin
  puts definition.defined_fields.keys.inspect
rescue StandardError
  'Error'
end

puts "\nDefined Columns (if available):"
begin
  puts definition.defined_columns.inspect
rescue StandardError
  'Error'
end

puts "\nTrying to call customize_columns (if it exists):"
# This might be a hook.
begin
  puts definition.method(:customize_columns).source_location
rescue StandardError
  'No source location'
end
