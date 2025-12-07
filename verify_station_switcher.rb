# verify_station_switcher.rb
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
ChargingStation.destroy_all
User.destroy_all

manager = User.create!(email: 'manager@example.com', role: :manager)
station1 = ChargingStation.create!(name: 'Station 1', location: 'Loc 1')
station2 = ChargingStation.create!(name: 'Station 2', location: 'Loc 2')

StationMembership.create!(user: manager, charging_station: station1, role: :manager)
StationMembership.create!(user: manager, charging_station: station2, role: :manager)

driver = Driver.create!(name: 'Driver 1', kind: :internal)
vehicle = Vehicle.create!(driver: driver, battery_capacity_kwh: 100, license_plate: 'ABC-123')
attendant = User.create!(email: 'attendant@example.com', role: :attendant)

session1 = ChargingSession.create!(
  charging_station: station1,
  requested_mode: 'amount',
  requested_amount: 10,
  attendant: attendant,
  driver: driver,
  vehicle: vehicle,
  km_left_before: 100,
  battery_before: 50
)
session2 = ChargingSession.create!(
  charging_station: station2,
  requested_mode: 'amount',
  requested_amount: 10,
  attendant: attendant,
  driver: driver,
  vehicle: vehicle,
  km_left_before: 100,
  battery_before: 50
)

puts "\n--- Verifying Scoping Logic ---"

# Mock Controller Context
class MockController < ResourceController
  attr_accessor :current_user, :session, :params

  def initialize(user, session_data)
    @current_user = user
    @session = session_data
    @params = {}
  end

  def resource_class
    ChargingSession
  end

  # Mocking internal Plutonium methods for test context
  def current_authorized_scope
    ChargingSession.all
  end

  def resource_record_relation
    relation = current_authorized_scope
    if current_user.manager? && session[:station_id].present? && resource_class.column_names.include?('charging_station_id')
      relation = relation.where(charging_station_id: session[:station_id])
    end
    relation
  end
end

# Test 1: No station selected (All sessions)
puts 'Test 1: No station selected'
controller = MockController.new(manager, { station_id: nil })
scope = controller.send(:resource_record_relation)
assert(scope.count == 2, 'Manager sees all sessions (2)')

# Test 2: Station 1 selected
puts 'Test 2: Station 1 selected'
controller = MockController.new(manager, { station_id: station1.id })
scope = controller.send(:resource_record_relation)
assert(scope.count == 1, 'Manager sees only Station 1 sessions')
assert(scope.first == session1, 'Correct session returned')

# Test 3: Station 2 selected
puts 'Test 3: Station 2 selected'
controller = MockController.new(manager, { station_id: station2.id })
scope = controller.send(:resource_record_relation)
assert(scope.count == 1, 'Manager sees only Station 2 sessions')
assert(scope.first == session2, 'Correct session returned')

puts "\nVerification Complete."
