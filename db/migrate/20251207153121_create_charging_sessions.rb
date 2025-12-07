class CreateChargingSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :charging_sessions do |t|
      t.references :charging_station, null: false, foreign_key: true
      t.references :attendant, null: false, foreign_key: { to_table: :users }
      t.references :vehicle, null: false, foreign_key: true
      t.references :driver, null: false, foreign_key: true
      t.decimal :km_left_before
      t.decimal :battery_before
      t.string :requested_mode
      t.decimal :requested_amount
      t.decimal :energy_kwh
      t.decimal :total_cost

      t.timestamps
    end
  end
end
