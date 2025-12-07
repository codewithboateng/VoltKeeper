# == Schema Information
#
# Table name: drivers
#
#  id         :integer          not null, primary key
#  kind       :integer
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Driver < ResourceRecord
  enum :kind, { internal: 0, external: 1 }

  has_many :vehicles
  has_many :charging_sessions
end
