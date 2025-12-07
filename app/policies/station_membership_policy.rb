class StationMembershipPolicy < ResourcePolicy
  def create?
    user.owner? || (user.manager? && manages_station_of_membership?)
  end

  def update?
    user.owner? || (user.manager? && manages_station_of_membership?)
  end

  def destroy?
    user.owner? || (user.manager? && manages_station_of_membership?)
  end

  def read?
    user.owner? || (user.manager? && manages_station_of_membership?)
  end

  def permitted_attributes_for_create
    %i[user_id charging_station_id role]
  end

  def permitted_attributes_for_update
    [:role]
  end

  relation_scope do |relation|
    if user.owner?
      relation
    elsif user.manager?
      relation.where(charging_station: user.charging_stations)
    else
      relation.none
    end
  end

  private

  def manages_station_of_membership?
    return true if record.new_record? && user.charging_stations.exists?(record.charging_station_id)
    return true if !record.new_record? && user.charging_stations.exists?(record.charging_station_id)

    false
  end
end
