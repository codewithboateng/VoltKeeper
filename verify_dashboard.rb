# verify_dashboard.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative 'config/environment'

def assert(condition, message)
  if condition
    puts "  ✅ #{message}"
  else
    puts "  ❌ #{message}"
  end
end

puts 'Setting up test data...'
ChargingSession.destroy_all
StationMembership.destroy_all
Vehicle.destroy_all
Driver.destroy_all
ChargingStation.destroy_all
User.destroy_all

owner = User.create!(email: 'owner@example.com', role: :owner)
manager = User.create!(email: 'manager@example.com', role: :manager)
attendant = User.create!(email: 'attendant@example.com', role: :attendant)

station1 = ChargingStation.create!(name: 'Station 1', location: 'Loc 1')
station2 = ChargingStation.create!(name: 'Station 2', location: 'Loc 2')

StationMembership.create!(user: manager, charging_station: station1, role: :manager)

driver_internal = Driver.create!(name: 'Internal Driver', kind: :internal)
driver_external = Driver.create!(name: 'External Driver', kind: :external)

vehicle1 = Vehicle.create!(driver: driver_internal, battery_capacity_kwh: 100, license_plate: 'INT-1')
vehicle2 = Vehicle.create!(driver: driver_external, battery_capacity_kwh: 100, license_plate: 'EXT-1')

# Create sessions
# Station 1: 2 sessions, 1 internal (10 cost), 1 external (20 cost)
ChargingSession.create!(
  charging_station: station1, attendant: attendant, driver: driver_internal, vehicle: vehicle1,
  requested_mode: 'amount', requested_amount: 10, total_cost: 10, energy_kwh: 2.5,
  km_left_before: 100, battery_before: 50
)
ChargingSession.create!(
  charging_station: station1, attendant: attendant, driver: driver_external, vehicle: vehicle2,
  requested_mode: 'amount', requested_amount: 20, total_cost: 20, energy_kwh: 5.0,
  km_left_before: 100, battery_before: 50
)

# Station 2: 1 session, 1 internal (30 cost)
ChargingSession.create!(
  charging_station: station2, attendant: attendant, driver: driver_internal, vehicle: vehicle1,
  requested_mode: 'amount', requested_amount: 30, total_cost: 30, energy_kwh: 7.5,
  km_left_before: 100, battery_before: 50
)

puts "\n--- Verifying Owner Dashboard ---"
# Mock Controller for Owner
class MockOwnerController < DashboardController
  attr_accessor :current_user, :session

  def initialize(user)
    @current_user = user
    @session = {}
  end

  def render(options)
    options[:json]
  end
end

controller = MockOwnerController.new(owner)
metrics = controller.owner_dashboard

assert(metrics[:total_revenue] == 60.0, 'Total Revenue: 60.0 (10+20+30)')
assert(metrics[:revenue_per_station]['Station 1'] == 30.0, 'Station 1 Revenue: 30.0')
assert(metrics[:revenue_per_station]['Station 2'] == 30.0, 'Station 2 Revenue: 30.0')
assert(metrics[:internal_vs_external]['internal'] == 40.0, 'Internal Revenue: 40.0 (10+30)')
assert(metrics[:internal_vs_external]['external'] == 20.0, 'External Revenue: 20.0')
assert(metrics[:kwh_dispensed] == 15.0, 'Total kWh: 15.0')

puts "\n--- Verifying Manager Dashboard (All Assigned) ---"
# Mock Controller for Manager
class MockManagerController < DashboardController
  attr_accessor :current_user, :session

  def initialize(user, session_data = {})
    @current_user = user
    @session = session_data
  end

  def render(options)
    options[:json]
  end
end

controller = MockManagerController.new(manager)
metrics = controller.manager_dashboard

assert(metrics[:total_revenue] == 30.0, 'Manager Total Revenue: 30.0 (Only Station 1)')
assert(metrics[:revenue_per_station]['Station 1'] == 30.0, 'Station 1 Revenue: 30.0')
assert(metrics[:revenue_per_station]['Station 2'].nil?, 'Station 2 Revenue: nil (Not assigned)')

puts "\n--- Verifying Manager Dashboard (Station Filtered) ---"
# Filter by Station 1 (Assigned)
controller = MockManagerController.new(manager, { station_id: station1.id })
metrics = controller.manager_dashboard
assert(metrics[:total_revenue] == 30.0, 'Filtered Revenue: 30.0')

puts "\nVerification Complete."
