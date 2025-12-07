# == Schema Information
#
# Table name: charging_sessions
#
#  id                  :integer          not null, primary key
#  battery_before      :decimal(, )
#  energy_kwh          :decimal(, )
#  km_left_before      :decimal(, )
#  requested_amount    :decimal(, )
#  requested_mode      :string
#  total_cost          :decimal(, )
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  attendant_id        :integer          not null
#  charging_station_id :integer          not null
#  driver_id           :integer          not null
#  vehicle_id          :integer          not null
#
# Indexes
#
#  index_charging_sessions_on_attendant_id         (attendant_id)
#  index_charging_sessions_on_charging_station_id  (charging_station_id)
#  index_charging_sessions_on_driver_id            (driver_id)
#  index_charging_sessions_on_vehicle_id           (vehicle_id)
#
# Foreign Keys
#
#  attendant_id         (attendant_id => users.id)
#  charging_station_id  (charging_station_id => charging_stations.id)
#  driver_id            (driver_id => drivers.id)
#  vehicle_id           (vehicle_id => vehicles.id)
#
class ChargingSession < ResourceRecord
  belongs_to :charging_station
  belongs_to :attendant, class_name: 'User'
  belongs_to :vehicle
  belongs_to :driver

  default_scope do
    if Current.role == 'owner'
      all
    elsif Current.user
      where(charging_station_id: ChargingStation.select(:id))
    else
      none
    end
  end
end
