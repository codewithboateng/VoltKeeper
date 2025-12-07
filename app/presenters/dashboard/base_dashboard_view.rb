module Dashboard
  class BaseDashboardView < Phlex::HTML
    include Phlex::Rails::Helpers::ContentFor
    include Phlex::Rails::Helpers::NumberToCurrency
    include Phlex::Rails::Helpers::NumberWithPrecision

    def initialize(metrics, current_user: nil, current_station_id: nil)
      @metrics = metrics || {}
      @current_user = current_user
      @current_station_id = current_station_id
    end

    def view_template
      content_for(:title) { page_title }

      make_page_title(page_title) if respond_to?(:make_page_title)

      div(class: "space-y-8 px-4 sm:px-6 py-4") do
        render_header
        render_summary_cards
        render_revenue_breakdown
        render_driver_mix
        render_peak_hours
        render_top_drivers
        render_heatmap
        render_recent_sessions
        render_station_performance
      end
    end

    private

    attr_reader :metrics, :current_station_id, :current_user

    def page_title
      "VoltKeeper Dashboard"
    end

    def render_header
      div(class: "flex flex-col md:flex-row md:items-center md:justify-between gap-3") do
        div do
          h1(class: "text-3xl font-semibold text-gray-900") { page_title }
          p(class: "text-sm text-gray-600") { header_caption }
        end
        button(type: "button",
               class: "inline-flex items-center gap-2 rounded-lg border border-gray-200 px-3 py-2 text-sm font-semibold text-gray-800 hover:bg-gray-50",
               data: { controller: "refresh", action: "click->refresh#refresh" }) do
          span { "Refresh" }
        end
      end
    end

    def header_caption
      "Live revenue, energy, and driver mix for your network."
    end

    def render_summary_cards
      div(class: "grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4") do
        kpi_card("Total Revenue", number_to_currency(metrics[:total_revenue]))
        kpi_card("Energy Dispensed", "#{format_kwh(metrics[:kwh_dispensed])} kWh")
        kpi_card("Sessions Logged", metrics[:session_count].to_i)
        kpi_card("Avg Ticket", number_to_currency(average_ticket))
      end
    end

    def render_revenue_breakdown
      section_block("Revenue by Station") do
        if metrics[:revenue_per_station].blank?
          p(class: "text-sm text-gray-500") { "No sessions recorded yet." }
        else
          metrics[:revenue_per_station].each do |station, total|
            div(class: "flex items-center justify-between py-2 border-b border-gray-100") do
              span(class: "font-medium text-gray-800") { station }
              span(class: "text-gray-700") { number_to_currency(total) }
            end
          end
        end
      end
    end

    def render_driver_mix
      totals = metrics[:internal_vs_external] || {}
      total_revenue = totals.values.sum

      section_block("Revenue by Driver Type") do
        div(class: "grid grid-cols-1 sm:grid-cols-2 gap-3") do
          %w[internal external].each do |bucket|
            amount = totals[bucket] || 0
            percent = total_revenue.positive? ? ((amount / total_revenue) * 100).round : 0
            label = bucket.capitalize

            div(class: "p-3 rounded-lg bg-white border border-gray-100 shadow-sm") do
              div(class: "flex items-center justify-between") do
                span(class: "text-gray-700 font-medium") { "#{label} (#{percent}%)" }
                span(class: "text-gray-900 font-semibold") { number_to_currency(amount) }
              end
              div(class: "mt-2 h-2 bg-gray-100 rounded-full overflow-hidden") do
                div(style: "width: #{percent}%", class: "h-full bg-emerald-500")
              end
            end
          end
        end
      end
    end

    def render_peak_hours
      section_block("Peak Hours (sessions)") do
        if metrics[:peak_hours].blank?
          p(class: "text-sm text-gray-500") { "No usage data yet." }
        else
          div(class: "grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-2") do
            metrics[:peak_hours].sort_by { |hour, _| hour }.each do |hour, count|
              div(class: "p-3 rounded-lg bg-gray-50 border border-gray-100 text-center") do
                div(class: "text-xs text-gray-600") { "#{hour}:00" }
                div(class: "text-lg font-semibold text-gray-900") { count.to_s }
              end
            end
          end
        end
      end
    end

    def render_top_drivers
      section_block("Top Drivers by Spend") do
        if metrics[:top_drivers].blank?
          p(class: "text-sm text-gray-500") { "No driver history yet." }
        else
          metrics[:top_drivers].each do |driver, total|
            div(class: "flex items-center justify-between py-2 border-b border-gray-100") do
              span(class: "text-gray-800 font-medium") { driver }
              span(class: "text-gray-700") { number_to_currency(total) }
            end
          end
        end
      end
    end

    def render_heatmap
      return if metrics[:heatmap].blank?

      section_block("Weekly Activity Heatmap") do
        days = %w[Mon Tue Wed Thu Fri Sat Sun]
        hours = metrics[:heatmap].values.flat_map(&:keys).uniq.sort

        div(class: "overflow-x-auto") do
          table(class: "min-w-full divide-y divide-gray-200 text-xs") do
            thead(class: "bg-gray-50") do
              tr do
                th(class: "px-2 py-2 text-left font-semibold text-gray-700") { "Day" }
                hours.each do |hour|
                  th(class: "px-2 py-2 text-center font-semibold text-gray-700") { "#{hour}:00" }
                end
              end
            end
            tbody do
              days.each do |day|
                tr do
                  td(class: "px-2 py-2 font-medium text-gray-800") { day }
                  hours.each do |hour|
                    intensity = metrics[:heatmap].dig(day, hour).to_i
                    color_class = heat_color(intensity, max_heat_value)
                    td(class: "px-2 py-2 text-center") do
                      span(class: "#{color_class} inline-block rounded-md px-2 py-1 text-xs font-semibold text-gray-800") { intensity.to_s }
                    end
                  end
                end
              end
            end
          end
        end
      end
    end

    def render_recent_sessions
      return if metrics[:recent_sessions].blank?

      section_block("Recent Sessions") do
        div(class: "overflow-x-auto") do
          table(class: "min-w-full divide-y divide-gray-200 text-sm") do
            thead(class: "bg-gray-50") do
              tr do
                %w[Driver Plate Station Energy Cost Attendant When].each do |label|
                  th(class: "px-3 py-2 text-left font-semibold text-gray-700") { label }
                end
              end
            end
            tbody(class: "divide-y divide-gray-100") do
              metrics[:recent_sessions].each do |session|
                tr do
                  td(class: "px-3 py-2") { badge(session[:driver], session[:kind]) }
                  td(class: "px-3 py-2 text-gray-700") { session[:license_plate].presence || "—" }
                  td(class: "px-3 py-2 text-gray-700") { session[:station] }
                  td(class: "px-3 py-2 text-gray-700") { "#{format_kwh(session[:energy_kwh])} kWh" }
                  td(class: "px-3 py-2 text-gray-900 font-semibold") { number_to_currency(session[:total_cost]) }
                  td(class: "px-3 py-2 text-gray-700") { session[:attendant] || "—" }
                  td(class: "px-3 py-2 text-gray-600") { format_timestamp(session[:created_at]) }
                end
              end
            end
          end
        end
      end
    end

    def render_station_performance
      return if metrics[:station_performance].blank?

      section_block("Station Performance") do
        div(class: "grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3") do
          metrics[:station_performance].each do |station|
            div(class: "p-3 rounded-lg bg-white border border-gray-100 shadow-sm") do
              div(class: "flex items-center justify-between") do
                h3(class: "font-semibold text-gray-900") { station[:name] }
                span(class: "text-xs text-gray-500") { "#{station[:sessions]} sessions" }
              end
              div(class: "mt-2 text-lg font-semibold text-gray-900") { number_to_currency(station[:revenue]) }
              div(class: "mt-1 h-2 bg-gray-100 rounded-full overflow-hidden") do
                width = station[:revenue] > 0 && max_station_revenue.positive? ? ((station[:revenue] / max_station_revenue) * 100).clamp(5, 100) : 5
                div(style: "width: #{width}%", class: "h-full bg-emerald-500")
              end
            end
          end
        end
      end
    end

    def section_block(title, &)
      div(class: "bg-white border border-gray-100 rounded-xl shadow-sm p-4") do
        h2(class: "text-lg font-semibold text-gray-900 mb-3") { title }
        yield if block_given?
      end
    end

    def kpi_card(title, value)
      div(class: "p-4 rounded-xl bg-white border border-gray-100 shadow-sm") do
        div(class: "text-sm text-gray-600") { title }
        div(class: "text-2xl font-semibold text-gray-900 mt-1") { value.to_s }
      end
    end

    def format_kwh(value)
      number_with_precision(value.to_f, precision: 1, strip_insignificant_zeros: true)
    end

    def format_timestamp(value)
      return "—" unless value

      value.strftime("%b %e, %H:%M")
    end

    def average_ticket
      return 0 if metrics[:session_count].to_i.zero?

      metrics[:total_revenue].to_f / metrics[:session_count].to_f
    end

    def badge(text, kind)
      label_class = kind == "internal" ? "bg-emerald-100 text-emerald-800" : "bg-indigo-100 text-indigo-800"
      span(class: "inline-flex items-center gap-1 rounded-full px-2 py-1 text-xs font-semibold #{label_class}") do
        span { text || "Unknown" }
      end
    end

    def heat_color(value, max)
      return "bg-gray-100" if max.zero?

      ratio = value.to_f / max
      case ratio
      when 0...0.25 then "bg-emerald-50"
      when 0.25...0.5 then "bg-emerald-100"
      when 0.5...0.75 then "bg-emerald-200"
      else "bg-emerald-300"
      end
    end

    def max_heat_value
      @max_heat_value ||= metrics[:heatmap].values.flat_map(&:values).map(&:to_i).max.to_i
    end

    def max_station_revenue
      @max_station_revenue ||= metrics[:station_performance].map { _1[:revenue].to_f }.max.to_f
    end
  end
end
