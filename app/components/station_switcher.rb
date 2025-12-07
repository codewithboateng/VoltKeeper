class StationSwitcher < Phlex::HTML
  include Phlex::Rails::Helpers::FormWith
  include Phlex::Rails::Helpers::Routes

  def initialize(current_user:, current_station_id:)
    @current_user = current_user
    @current_station_id = current_station_id
  end

  def view_template
    return unless @current_user.manager?

    div(class: 'station-switcher p-4 bg-white border border-gray-100 rounded-lg shadow-sm') do
      form_with(url: update_current_station_path,
                method: :post,
                data: { controller: 'station-switcher' }) do |f|
        div(class: 'flex items-center gap-2') do
          span(class: 'font-medium') { 'Managing Station:' }

          f.select :station_id,
                   options_for_select,
                   { selected: @current_station_id, include_blank: 'All Stations' },
                   { data: { action: 'change->station-switcher#change' },
                     class: 'form-select rounded border-gray-300' }
        end
      end
    end
  end

  private

  def options_for_select
    @current_user.charging_stations.map { |s| [s.name, s.id] }
  end
end
