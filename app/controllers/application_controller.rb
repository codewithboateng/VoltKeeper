class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :set_current_context

  helper_method :make_page_title

  def after_sign_in_path_for(resource)
    if resource.owner?
      owner_dashboard_path
    else
      manager_dashboard_path
    end
  end

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end

  # Plutonium layout helper: set the current page title for UI chrome.
  def make_page_title(title)
    view_context.content_for(:title) { title }
  end

  def update_current_station
    station_id = params[:station_id]
    if station_id.present?
      station = current_user.charging_stations.find_by(id: station_id)
      if station
        session[:station_id] = station.id
        flash[:notice] = "Switched to #{station.name}"
      else
        flash[:alert] = 'Invalid station selected.'
      end
    else
      session[:station_id] = nil
      flash[:notice] = 'Viewing all stations.'
    end
    redirect_back(fallback_location: root_path)
  end

  private

  def set_current_context
    return unless defined?(current_user)

    Current.user = current_user
    Current.role = current_user&.role
  end
end
