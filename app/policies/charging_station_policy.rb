class ChargingStationPolicy < ResourcePolicy
  def create?
    user.owner?
  end

  def update?
    user.owner? || (user.manager? && associated_station?)
  end

  def destroy?
    user.owner?
  end

  def read?
    user.owner? || associated_station?
  end

  def permitted_attributes_for_create
    %i[name location]
  end

  def permitted_attributes_for_update
    if user.owner? || user.manager?
      %i[name location]
    else
      []
    end
  end

  relation_scope do |relation|
    if user.owner?
      relation
    else
      user.charging_stations
    end
  end

  private

  def associated_station?
    user.charging_stations.exists?(record.id)
  end
end
