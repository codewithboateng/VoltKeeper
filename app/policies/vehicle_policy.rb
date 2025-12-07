class VehiclePolicy < ResourcePolicy
  def create?
    true
  end

  def update?
    true
  end

  def destroy?
    user.owner?
  end

  def read?
    true
  end

  def permitted_attributes_for_create
    %i[driver_id battery_capacity_kwh license_plate]
  end

  def permitted_attributes_for_update
    %i[driver_id battery_capacity_kwh license_plate]
  end

  relation_scope do |relation|
    relation
  end
end
