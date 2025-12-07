class ChargingSessionPolicy < ResourcePolicy
  def create?
    user.owner? || (user.manager? && manages_station_of_session?) || (user.attendant? && manages_station_of_session?)
  end

  def update?
    user.owner? || (user.manager? && manages_station_of_session?)
  end

  def destroy?
    user.owner?
  end

  def read?
    user.owner? || manages_station_of_session?
  end

  def permitted_attributes_for_create
    %i[charging_station_id attendant_id vehicle_id driver_id km_left_before battery_before requested_mode
       requested_amount energy_kwh total_cost]
  end

  def permitted_attributes_for_update
    if user.owner? || user.manager?
      %i[charging_station_id attendant_id vehicle_id driver_id km_left_before battery_before requested_mode
         requested_amount energy_kwh total_cost]
    else
      []
    end
  end

  relation_scope do |relation|
    if user.owner?
      relation
    else
      relation.where(charging_station: user.charging_stations)
    end
  end

  private

  def manages_station_of_session?
    return true if record.new_record? && user.charging_stations.exists?(record.charging_station_id)
    return true if !record.new_record? && user.charging_stations.exists?(record.charging_station_id)

    false
  end
end
