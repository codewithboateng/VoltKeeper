# verify_rls.rb

puts 'Verifying Simulated RLS...'

# Reset Current
Current.user = nil
Current.role = nil

# 1. Owner Check
owner = User.find_by(role: :owner)
Current.user = owner
Current.role = owner.role

puts "\n--- Owner (#{owner.email}) ---"
puts "Stations: #{ChargingStation.count} (Expected: 10)"
puts "Sessions: #{ChargingSession.count} (Expected: 200)"

if ChargingStation.count == 10 && ChargingSession.count == 200
  puts '✅ Owner sees all data.'
else
  puts '❌ Owner data mismatch.'
end

# 2. Manager Check
manager = User.find_by(role: :manager)
Current.user = manager
Current.role = manager.role

# Calculate expected
# We want to know how many stations/sessions the manager SHOULD see.
# This is simply their assigned stations and the sessions for those stations.
# We use StationMembership directly to avoid any default_scope interference from ChargingStation.
manager_station_ids = StationMembership.where(user: manager).pluck(:charging_station_id)
expected_stations = manager_station_ids.count
expected_sessions = ChargingSession.unscoped.where(charging_station_id: manager_station_ids).count

puts "\n--- Manager (#{manager.email}) ---"
puts "Stations: #{ChargingStation.count} (Expected: #{expected_stations})"
puts "Sessions: #{ChargingSession.count} (Expected: #{expected_sessions})"
puts "Manager Station IDs: #{manager_station_ids.inspect}"
puts "SQL: #{ChargingSession.all.to_sql}"

if ChargingStation.count == expected_stations && ChargingSession.count == expected_sessions
  puts '✅ Manager sees scoped data.'
else
  puts '❌ Manager data mismatch.'
end

# 3. Attendant Check
attendant = User.find_by(role: :attendant)
Current.user = attendant
Current.role = attendant.role

# Calculate expected
attendant_station_ids = StationMembership.where(user: attendant).pluck(:charging_station_id)
expected_stations = attendant_station_ids.count
expected_sessions = ChargingSession.unscoped.where(charging_station_id: attendant_station_ids).count

puts "\n--- Attendant (#{attendant.email}) ---"
puts "Stations: #{ChargingStation.count} (Expected: #{expected_stations})"
puts "Sessions: #{ChargingSession.count} (Expected: #{expected_sessions})"
puts "Attendant Station IDs: #{attendant_station_ids.inspect}"

if ChargingStation.count == expected_stations && ChargingSession.count == expected_sessions
  puts '✅ Attendant sees scoped data.'
else
  puts '❌ Attendant data mismatch.'
end

# 4. No User Check
Current.user = nil
Current.role = nil

puts "\n--- No User ---"
puts "Stations: #{ChargingStation.count} (Expected: 0)"
puts "Sessions: #{ChargingSession.count} (Expected: 0)"

if ChargingStation.count == 0 && ChargingSession.count == 0
  puts '✅ Guest sees no data.'
else
  puts '❌ Guest data leak.'
end
