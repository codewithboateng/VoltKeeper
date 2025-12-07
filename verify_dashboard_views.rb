# verify_dashboard_views.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative 'config/environment'

def assert(condition, message)
  if condition
    puts "  ✅ #{message}"
  else
    puts "  ❌ #{message}"
  end
end

puts 'Verifying Dashboard Views...'

metrics = {
  total_revenue: 1234.56,
  revenue_per_station: { 'Station A' => 500.0, 'Station B' => 734.56 },
  internal_vs_external: { 'internal' => 800.0, 'external' => 434.56 },
  peak_hours: { '09' => 10, '10' => 15, '18' => 20 },
  kwh_dispensed: 500.5,
  top_drivers: { 'Alice' => 200.0, 'Bob' => 150.0 }
}

puts "\n--- Owner Dashboard View ---"
view = Dashboard::OwnerDashboardView.new(metrics)
output = view.call

assert(output.include?('Owner Dashboard'), 'Contains Title')
assert(output.include?('$1,234.56'), 'Contains Total Revenue')
assert(output.include?('500.5 kWh'), 'Contains kWh')
assert(output.include?('Station A'), 'Contains Station A')
assert(output.include?('Internal (65%)'), 'Contains Internal Chart')
assert(output.include?('Alice'), 'Contains Top Driver')

puts "\n--- Manager Dashboard View ---"
view = Dashboard::ManagerDashboardView.new(metrics)
output = view.call

assert(output.include?('Manager Dashboard'), 'Contains Title')
assert(output.include?('$1,234.56'), 'Contains Total Revenue')
assert(output.include?('Station B'), 'Contains Station B')

puts "\nVerification Complete."
