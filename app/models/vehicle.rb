# == Schema Information
#
# Table name: vehicles
#
#  id                   :integer          not null, primary key
#  battery_capacity_kwh :decimal(, )
#  license_plate        :string
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  driver_id            :integer          not null
#
# Indexes
#
#  index_vehicles_on_driver_id  (driver_id)
#
# Foreign Keys
#
#  driver_id  (driver_id => drivers.id)
#
class Vehicle < ResourceRecord
  belongs_to :driver, optional: true
  has_many :charging_sessions
end
