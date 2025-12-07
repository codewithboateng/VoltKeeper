# verify_interaction.rb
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

attendant = User.create!(email: 'attendant@example.com', role: :attendant)
other_attendant = User.create!(email: 'other@example.com', role: :attendant)
station = ChargingStation.create!(name: 'Station 1', location: 'Loc 1')
StationMembership.create!(user: attendant, charging_station: station, role: :attendant)

driver = Driver.create!(name: 'Driver 1', kind: :internal)
vehicle = Vehicle.create!(driver: driver, battery_capacity_kwh: 100, license_plate: 'ABC-123')

puts "\n--- Verifying 'amount' mode ---"
outcome = ChargingSessionCreator.call(
  view_context: nil,
  attendant_user: attendant,
  charging_station: station,
  driver: driver,
  vehicle: vehicle,
  requested_mode: 'amount',
  requested_amount: 40.0,
  km_left_before: 100,
  battery_before: 50
)

if outcome.success?
  session = outcome.value
  assert(session.persisted?, 'Session saved')
  assert(session.energy_kwh == 10.0, 'Energy calculated correctly (40 / 4 = 10)')
  assert(session.total_cost == 40.0, 'Cost is requested amount')
else
  puts "  ❌ Interaction failed: #{outcome.messages}"
end

puts "\n--- Verifying 'full' mode ---"
outcome = ChargingSessionCreator.call(
  view_context: nil,
  attendant_user: attendant,
  charging_station: station,
  driver: driver,
  vehicle: vehicle,
  requested_mode: 'full',
  requested_amount: 0,
  km_left_before: 100,
  battery_before: 50
)

if outcome.success?
  session = outcome.value
  expected_energy = 100 * 0.5 # 50 kWh
  expected_cost = expected_energy * 4.0 # 200.0
  assert(session.persisted?, 'Session saved')
  assert(session.energy_kwh == expected_energy, 'Energy calculated correctly (50% of 100kWh = 50)')
  assert(session.total_cost == expected_cost, 'Cost calculated correctly (50 * 4 = 200)')
else
  puts "  ❌ Interaction failed: #{outcome.messages}"
end

puts "\n--- Verifying Validation (Attendant Membership) ---"
interaction = ChargingSessionCreator.new(
  view_context: nil,
  attendant_user: other_attendant, # Not a member
  charging_station: station,
  driver: driver,
  vehicle: vehicle,
  requested_mode: 'amount',
  requested_amount: 20.0,
  km_left_before: 100,
  battery_before: 50
)

assert(!interaction.valid?, 'Interaction should be invalid')
assert(interaction.errors[:attendant_user].include?('does not belong to this station'), 'Correct error message')

puts "\nVerification Complete."
