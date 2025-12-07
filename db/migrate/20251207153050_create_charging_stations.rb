class CreateChargingStations < ActiveRecord::Migration[8.1]
  def change
    create_table :charging_stations do |t|
      t.string :name
      t.string :location

      t.timestamps
    end
  end
end
