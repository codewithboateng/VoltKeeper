class DriverDefinition < ResourceDefinition
  field :name
  field :kind

  input :name
  input :kind

  filter :name, with: TextFilter
  filter :kind, with: TextFilter

  filter :kind, with: TextFilter

  column :row_number, label: '#'
  column :name
  column :kind
end
