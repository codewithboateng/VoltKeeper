class CreateStationMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :station_memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :charging_station, null: false, foreign_key: true
      t.integer :role

      t.timestamps
    end
  end
end
