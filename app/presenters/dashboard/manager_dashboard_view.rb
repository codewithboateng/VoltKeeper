module Dashboard
  class ManagerDashboardView < BaseDashboardView
    private

    def page_title
      "Manager Dashboard"
    end

    def header_caption
      "Monitor the stations assigned to you and coach attendants in real time."
    end

    def render_header
      div(class: "flex flex-col gap-3 md:flex-row md:items-center md:justify-between") do
        div do
          h1(class: "text-3xl font-semibold text-gray-900") { page_title }
          p(class: "text-sm text-gray-600") { header_caption }
        end

        render StationSwitcher.new(current_user: current_user, current_station_id: current_station_id) if current_user
      end
    end
  end
end
