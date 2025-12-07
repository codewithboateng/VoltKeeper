class DriverPolicy < ResourcePolicy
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
    %i[name kind]
  end

  def permitted_attributes_for_update
    %i[name kind]
  end

  relation_scope do |relation|
    relation
  end
end
