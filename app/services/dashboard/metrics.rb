module Dashboard
  class Metrics
    def initialize(sessions:)
      @sessions = sessions || ChargingSession.none
    end

    def summary
      {
        total_revenue: total_revenue,
        revenue_per_station: revenue_per_station,
        internal_vs_external: internal_vs_external,
        peak_hours: peak_hours,
        kwh_dispensed: kwh_dispensed,
        top_drivers: top_drivers,
        session_count: @sessions.count,
        heatmap: heatmap,
        recent_sessions: recent_sessions,
        station_performance: station_performance
      }
    end

    def total_revenue
      safe_total(@sessions.sum(:total_cost))
    end

    def revenue_per_station
      totals = @sessions.joins(:charging_station).group('charging_stations.name').sum(:total_cost)
      normalize_totals(totals)
    end

    def internal_vs_external
      totals = @sessions.joins(:driver).group('drivers.kind').sum(:total_cost)
      {
        'internal' => safe_total(totals['internal']),
        'external' => safe_total(totals['external'])
      }
    end

    def peak_hours
      @sessions.group_by { |session| session.created_at&.strftime('%H') }.transform_values(&:count)
    end

    def kwh_dispensed
      safe_total(@sessions.sum(:energy_kwh))
    end

    def top_drivers(limit = 5)
      totals = @sessions.joins(:driver).group('drivers.name').sum(:total_cost)
      normalize_totals(totals).sort_by { |_driver, total| -total }.first(limit).to_h
    end

    def recent_sessions(limit = 10)
      @sessions
        .includes(:driver, :charging_station, :attendant, :vehicle)
        .order(created_at: :desc)
        .limit(limit)
        .map do |session|
          {
            driver: session.driver&.name,
            kind: session.driver&.kind,
            station: session.charging_station&.name,
            attendant: session.attendant&.email || session.attendant&.name,
            energy_kwh: safe_total(session.energy_kwh),
            total_cost: safe_total(session.total_cost),
            created_at: session.created_at,
            license_plate: session.vehicle&.license_plate
          }
        end
    end

    def station_performance
      totals = @sessions.joins(:charging_station)
                       .group('charging_stations.id', 'charging_stations.name')
                       .select('charging_stations.id, charging_stations.name, SUM(total_cost) AS revenue, COUNT(*) AS sessions')

      totals.map do |row|
        {
          id: row.id,
          name: row.name,
          revenue: safe_total(row.revenue),
          sessions: row.sessions.to_i
        }
      end.sort_by { |row| -row[:revenue] }
    end

    def heatmap
      buckets = Hash.new { |hash, key| hash[key] = Hash.new(0) }

      @sessions.find_each do |session|
        next unless session.created_at

        day = session.created_at.strftime('%a')
        hour = session.created_at.strftime('%H')
        buckets[day][hour] += 1
      end

      buckets
    end

    private

    def normalize_totals(hash)
      hash.transform_values { |value| safe_total(value) }
    end

    def safe_total(value)
      value.to_f
    end
  end
end
