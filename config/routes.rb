Rails.application.routes.draw do
  devise_for :users
  register_resource ChargingStation
  register_resource StationMembership
  register_resource Driver
  register_resource Vehicle
  register_resource ChargingSession
  register_resource User

  root 'dashboard#index'

  resource :dashboard, only: [], controller: :dashboard do
    get :owner
    get :manager
  end

  resources :charging_stations
  resources :charging_sessions
  resources :drivers
  resources :vehicles
  resources :station_memberships

  post 'update_current_station', to: 'application#update_current_station'

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
