class CreateVehicles < ActiveRecord::Migration[8.1]
  def change
    create_table :vehicles do |t|
      t.references :driver, null: false, foreign_key: true
      t.decimal :battery_capacity_kwh
      t.string :license_plate

      t.timestamps
    end
  end
end
