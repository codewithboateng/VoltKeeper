class StationMembershipDefinition < ResourceDefinition
  # Inherit flexible scope from ResourceDefinition.
  field :user
  field :charging_station
  field :role

  input :user
  input :charging_station
  input :role

  filter :user, with: TextFilter
  filter :charging_station, with: TextFilter
  filter :role, with: TextFilter

  filter :role, with: TextFilter

  column :row_number, label: '#'
  column :user
  column :charging_station
  column :role
end
