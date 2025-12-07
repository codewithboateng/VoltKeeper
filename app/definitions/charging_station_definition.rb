class ChargingStationDefinition < ResourceDefinition
  # Use default plutonium scope; keep fields/filters for resource UI.

  field :name
  field :location

  input :name
  input :location

  filter :name, with: TextFilter
  filter :location, with: TextFilter

  sort :name
  sort :created_at

  column :row_number, label: '#'
  column :name
  column :location
  column :created_at
end
