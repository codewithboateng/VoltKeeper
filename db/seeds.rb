# db/seeds.rb

puts 'Cleaning up existing data...'
ChargingSession.destroy_all
StationMembership.destroy_all
Vehicle.destroy_all
Driver.destroy_all
ChargingStation.destroy_all
User.destroy_all

puts 'Creating Users...'
owner = User.create!(email: 'owner@example.com', role: :owner, password: "password", password_confirmation: "password")

# Set context to owner to bypass RLS during seeding
Current.user = owner
Current.role = owner.role

managers = 3.times.map do |i|
  User.create!(email: "manager#{i+1}@example.com", role: :manager, password: "password", password_confirmation: "password")
end

attendants = 5.times.map do |i|
  User.create!(email: "attendant#{i+1}@example.com", role: :attendant, password: "password", password_confirmation: "password")
end

puts 'Creating Stations...'
stations = Array.new(10) do |i|
  ChargingStation.create!(name: "Station #{i + 1}", location: "Location #{i + 1}")
end

puts 'Assigning Attendants to Stations...'
attendants.each do |attendant|
  stations.sample(2).each do |station|
    StationMembership.create!(user: attendant, charging_station: station, role: :attendant)
  end
end

puts 'Assigning Managers to Stations...'
managers.each_with_index do |manager, i|
  # Assign each manager to 2 stations, ensuring some overlap or distribution
  # Manager 1: Station 1, 2
  # Manager 2: Station 3, 4
  # Manager 3: Station 5, 6
  # Remaining stations 7-10 unmanaged for now or assigned to random

  start_idx = i * 2
  stations[start_idx, 2].each do |station|
    StationMembership.create!(user: manager, charging_station: station, role: :manager)
  end
end

puts 'Creating Drivers and Vehicles...'
drivers = []
vehicles = []

10.times do |i|
  driver = Driver.create!(name: "Internal Driver #{i + 1}", kind: :internal)
  vehicle = Vehicle.create!(driver: driver, battery_capacity_kwh: [60, 75, 100].sample, license_plate: "INT-#{i + 1}")
  drivers << driver
  vehicles << vehicle
end

10.times do |i|
  driver = Driver.create!(name: "External Driver #{i + 1}", kind: :external)
  vehicle = Vehicle.create!(driver: driver, battery_capacity_kwh: [60, 75, 100].sample, license_plate: "EXT-#{i + 1}")
  drivers << driver
  vehicles << vehicle
end

puts 'Creating Charging Sessions...'
200.times do |i|
  attendant = attendants.sample
  station = attendant.charging_stations.sample
  # Fallback if attendant has no stations (shouldn't happen with above logic but safe)
  station ||= stations.sample

  vehicle = vehicles.sample
  driver = vehicle.driver

  mode = %w[amount full].sample
  amount = mode == 'amount' ? [10, 20, 30, 50].sample : nil

  # Randomize created_at within last 30 days
  created_at = Time.now - rand(30.days)

  outcome = ChargingSessionCreator.call(
    charging_station: station,
    attendant_user: attendant,
    driver: driver,
    vehicle: vehicle,
    requested_mode: mode,
    requested_amount: amount,
    km_left_before: rand(10..100),
    battery_before: rand(10..50),
    view_context: ActionController::Base.new.view_context
  )

  if outcome.success?
    # Manually update created_at since interaction sets it to now
    outcome.value.update_columns(created_at: created_at, updated_at: created_at)
  else
    puts "Failed to create session #{i}: #{outcome.inspect}"
  end
end

puts 'Seed data generation complete!'
puts "Users: #{User.count}"
puts "Stations: #{ChargingStation.count}"
puts "Drivers: #{Driver.count}"
puts "Sessions: #{ChargingSession.count}"
