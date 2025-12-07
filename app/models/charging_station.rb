# == Schema Information
#
# Table name: charging_stations
#
#  id         :integer          not null, primary key
#  location   :string
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class ChargingStation < ResourceRecord
  default_scope do
    if Current.role == 'owner'
      all
    elsif Current.user
      joins(:station_memberships).where(station_memberships: { user_id: Current.user.id })
    else
      none
    end
  end

  has_many :station_memberships
  has_many :users, through: :station_memberships
  has_many :charging_sessions
end
