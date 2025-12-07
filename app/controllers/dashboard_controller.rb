class DashboardController < PlutoniumController
  def index
    return redirect_to new_user_session_path unless current_user

    redirect_to(current_user.owner? ? owner_dashboard_path : manager_dashboard_path)
  end

  def owner
    @metrics = owner_dashboard

    respond_to do |format|
      format.html { render Dashboard::OwnerDashboardView.new(@metrics, current_user: current_user) }
      format.json { render json: @metrics }
    end
  end

  def manager
    @metrics = manager_dashboard

    respond_to do |format|
      format.html do
        render Dashboard::ManagerDashboardView.new(
          @metrics,
          current_user: current_user,
          current_station_id: session[:station_id]
        )
      end
      format.json { render json: @metrics }
    end
  end

  def owner_dashboard
    set_current_attributes
    Dashboard::Metrics.new(sessions: ChargingSession.all).summary
  end

  def manager_dashboard
    set_current_attributes
    Dashboard::Metrics.new(sessions: scoped_manager_sessions).summary
  end

  private

  def set_current_attributes
    return unless current_user

    Current.user = current_user
    Current.role = current_user.role
  end

  def scoped_manager_sessions
    scope = ChargingSession.all
    return scope unless current_user

    if current_user.manager?
      scope = scope.where(charging_station_id: session[:station_id]) if session[:station_id].present?
    elsif current_user.attendant?
      scope = scope.where(attendant_id: current_user.id)
    end

    scope
  end
end
