require 'bigdecimal'
require 'bigdecimal/util'

class ChargingSessionCreator < ResourceInteraction
  attr_accessor :attendant_user, :charging_station, :driver, :vehicle

  attribute :requested_mode, :string
  attribute :requested_amount, :float
  attribute :km_left_before, :integer
  attribute :battery_before, :integer
  attribute :charging_station_id, :integer
  attribute :driver_id, :integer
  attribute :vehicle_id, :integer
  attribute :attendant_id, :integer

  validates :attendant_user, :charging_station, :driver, :vehicle, :requested_mode, presence: true
  validates :requested_mode, inclusion: { in: %w[amount full] }
  validates :battery_before,
            presence: true,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :requested_amount, presence: true, numericality: { greater_than: 0 }, if: :amount_mode?
  validate :attendant_belongs_to_station

  def execute
    resolve_associations!
    energy_kwh = calculate_energy
    total_cost = calculate_cost(energy_kwh)

    session = ChargingSession.new(
      attendant: attendant_user,
      charging_station: charging_station,
      driver: driver,
      vehicle: vehicle,
      requested_mode: requested_mode,
      requested_amount: requested_amount,
      km_left_before: km_left_before,
      battery_before: battery_before,
      energy_kwh: energy_kwh,
      total_cost: total_cost
    )

    if session.save
      succeed(session)
    else
      failed(session.errors)
    end
  end

  private

  def calculate_energy
    if amount_mode?
      BigDecimal(requested_amount.to_s) / rate_per_kwh
    else
      # Full charge: (Capacity * (100 - Current%) / 100)
      capacity = BigDecimal(vehicle.battery_capacity_kwh.to_s)
      current_level = BigDecimal(battery_before.to_s)
      capacity * ((BigDecimal('100') - current_level) / BigDecimal('100'))
    end
  end

  def calculate_cost(energy)
    return BigDecimal(requested_amount.to_s) if amount_mode?

    energy * rate_per_kwh
  end

  def attendant_belongs_to_station
    return unless attendant_user && charging_station

    return if StationMembership.exists?(user: attendant_user, charging_station: charging_station)

    errors.add(:attendant_user, 'does not belong to this station')
  end

  def rate_per_kwh
    @rate_per_kwh ||= BigDecimal('4.0')
  end

  def amount_mode?
    requested_mode == 'amount'
  end

  def resolve_associations!
    self.charging_station ||= ChargingStation.find_by(id: charging_station_id)
    self.driver ||= Driver.find_by(id: driver_id)
    self.vehicle ||= Vehicle.find_by(id: vehicle_id)
    self.attendant_user ||= User.find_by(id: attendant_id)
  end
end
