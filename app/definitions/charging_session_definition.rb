class ChargingSessionDefinition < ResourceDefinition
  # Use default plutonium scope; expose useful columns for attendants/managers.

  field :charging_station
  field :attendant
  field :vehicle
  field :driver
  field :total_cost
  field :energy_kwh
  field :created_at

  input :charging_station
  input :attendant
  input :vehicle
  input :driver
  input :km_left_before
  input :battery_before
  input :requested_mode
  input :requested_amount
  input :energy_kwh
  input :total_cost

  filter :charging_station, with: TextFilter
  filter :attendant, with: TextFilter
  filter :driver, with: TextFilter
  filter :created_at, with: TextFilter

  sort :created_at
  sort :total_cost

  column :row_number, label: '#'
  column :charging_station
  column :attendant
  column :vehicle
  column :driver
  column :total_cost
  column :energy_kwh
  column :created_at
end
