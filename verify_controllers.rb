# verify_controllers.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative 'config/environment'

def assert(condition, message)
  if condition
    puts "  ✅ #{message}"
  else
    puts "  ❌ #{message}"
  end
end

puts 'Verifying Controllers...'

controllers = [
  DriversController,
  VehiclesController,
  ChargingStationsController,
  StationMembershipsController,
  ChargingSessionsController
]

controllers.each do |controller|
  assert(controller < ResourceController, "#{controller} inherits from ResourceController")
end

assert(ChargingSessionsController.instance_method(:create).owner == ChargingSessionsController,
       'ChargingSessionsController overrides create')
assert(DriversController.instance_method(:create).owner != DriversController, 'DriversController uses default create')

puts "\nVerification Complete."
