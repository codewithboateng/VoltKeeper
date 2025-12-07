# verify_policies.rb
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
other_manager = User.create!(email: 'other@example.com', role: :manager)

station1 = ChargingStation.create!(name: 'Station 1', location: 'Loc 1')
station2 = ChargingStation.create!(name: 'Station 2', location: 'Loc 2')

StationMembership.create!(user: manager, charging_station: station1, role: :manager)
StationMembership.create!(user: attendant, charging_station: station1, role: :attendant)

puts "\n--- Verifying ChargingStationPolicy ---"
policy = ChargingStationPolicy.new(station1, user: owner, entity_scope: nil)
assert(policy.create?, 'Owner can create station')
assert(policy.update?, 'Owner can update station')
assert(policy.destroy?, 'Owner can destroy station')

policy = ChargingStationPolicy.new(station1, user: manager, entity_scope: nil)
assert(!policy.create?, 'Manager cannot create station')
assert(policy.update?, 'Manager can update assigned station')
assert(!policy.destroy?, 'Manager cannot destroy station')

policy = ChargingStationPolicy.new(station2, user: manager, entity_scope: nil)
assert(!policy.update?, 'Manager cannot update unassigned station')

policy = ChargingStationPolicy.new(station1, user: attendant, entity_scope: nil)
assert(!policy.update?, 'Attendant cannot update station')
assert(policy.read?, 'Attendant can read assigned station')

puts "\n--- Verifying StationMembershipPolicy ---"
membership = StationMembership.new(user: attendant, charging_station: station1, role: :attendant)
policy = StationMembershipPolicy.new(membership, user: manager, entity_scope: nil)
assert(policy.create?, 'Manager can create membership for assigned station')

membership2 = StationMembership.new(user: attendant, charging_station: station2, role: :attendant)
policy = StationMembershipPolicy.new(membership2, user: manager, entity_scope: nil)
assert(!policy.create?, 'Manager cannot create membership for unassigned station')

policy = StationMembershipPolicy.new(membership, user: attendant, entity_scope: nil)
assert(!policy.create?, 'Attendant cannot create membership')
assert(!policy.read?, 'Attendant cannot read membership') # Based on implementation

puts "\n--- Verifying ChargingSessionPolicy ---"
session = ChargingSession.new(charging_station: station1, attendant: attendant)
policy = ChargingSessionPolicy.new(session, user: attendant, entity_scope: nil)
assert(policy.create?, 'Attendant can create session for assigned station')

session2 = ChargingSession.new(charging_station: station2, attendant: attendant)
policy = ChargingSessionPolicy.new(session2, user: attendant, entity_scope: nil)
assert(!policy.create?, 'Attendant cannot create session for unassigned station')

puts "\n--- Verifying Scopes ---"
# ChargingStation Scope
scope = ChargingStationPolicy.new(ChargingStation, user: manager, entity_scope: nil).apply_scope(ChargingStation.all,
                                                                                                 type: :active_record_relation)
assert(scope.include?(station1), 'Manager sees assigned station')
assert(!scope.include?(station2), 'Manager does not see unassigned station')

# ChargingSession Scope
ChargingSession.create!(charging_station: station1, attendant: attendant, requested_mode: 'manual',
                        requested_amount: 10)
ChargingSession.create!(charging_station: station2, attendant: attendant, requested_mode: 'manual',
                        requested_amount: 10)

scope = ChargingSessionPolicy.new(ChargingSession, user: manager).apply_scope(ChargingSession.all,
                                                                              type: :active_record_relation)
assert(scope.count == 1, 'Manager sees only sessions for assigned station')

puts "\nVerification Complete."
