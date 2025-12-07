class ResourceController < PlutoniumController
  include Plutonium::Resource::Controller

  def resource_record_relation
    relation = super

    relation ||= current_authorized_scope if respond_to?(:current_authorized_scope, true)
    relation = resource_class.all unless relation.is_a?(ActiveRecord::Relation)

    if relation && current_user.manager? && session[:station_id].present? && resource_class.column_names.include?('charging_station_id')
      relation = relation.where(charging_station_id: session[:station_id])
    end

    relation
  end

  # Expose current definition to views/forms that expect `definition`.
  def definition
    current_definition if respond_to?(:current_definition, true)
  end
  helper_method :definition

  private def logout_url
    destroy_user_session_path
  end
  helper_method :logout_url
end
