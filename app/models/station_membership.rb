# == Schema Information
#
# Table name: station_memberships
#
#  id                  :integer          not null, primary key
#  role                :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  charging_station_id :integer          not null
#  user_id             :integer          not null
#
# Indexes
#
#  index_station_memberships_on_charging_station_id  (charging_station_id)
#  index_station_memberships_on_user_id              (user_id)
#
# Foreign Keys
#
#  charging_station_id  (charging_station_id => charging_stations.id)
#  user_id              (user_id => users.id)
#
class StationMembership < ResourceRecord
  belongs_to :user
  belongs_to :charging_station

  enum :role, { manager: 0, attendant: 1 }
end
