class VehicleDefinition < ResourceDefinition
  field :license_plate
  field :driver
  field :battery_capacity_kwh

  input :license_plate
  input :driver
  input :battery_capacity_kwh

  filter :license_plate, with: TextFilter
  filter :driver, with: TextFilter

  filter :driver, with: TextFilter

  column :row_number, label: '#'
  column :license_plate
  column :driver
  column :battery_capacity_kwh
end
