# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_07_190248) do
  create_table "charging_sessions", force: :cascade do |t|
    t.integer "attendant_id", null: false
    t.decimal "battery_before"
    t.integer "charging_station_id", null: false
    t.datetime "created_at", null: false
    t.integer "driver_id", null: false
    t.decimal "energy_kwh"
    t.decimal "km_left_before"
    t.decimal "requested_amount"
    t.string "requested_mode"
    t.decimal "total_cost"
    t.datetime "updated_at", null: false
    t.integer "vehicle_id", null: false
    t.index ["attendant_id"], name: "index_charging_sessions_on_attendant_id"
    t.index ["charging_station_id"], name: "index_charging_sessions_on_charging_station_id"
    t.index ["driver_id"], name: "index_charging_sessions_on_driver_id"
    t.index ["vehicle_id"], name: "index_charging_sessions_on_vehicle_id"
  end

  create_table "charging_stations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "location"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "drivers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "kind"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "station_memberships", force: :cascade do |t|
    t.integer "charging_station_id", null: false
    t.datetime "created_at", null: false
    t.integer "role"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["charging_station_id"], name: "index_station_memberships_on_charging_station_id"
    t.index ["user_id"], name: "index_station_memberships_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "vehicles", force: :cascade do |t|
    t.decimal "battery_capacity_kwh"
    t.datetime "created_at", null: false
    t.integer "driver_id", null: false
    t.string "license_plate"
    t.datetime "updated_at", null: false
    t.index ["driver_id"], name: "index_vehicles_on_driver_id"
  end

  add_foreign_key "charging_sessions", "charging_stations"
  add_foreign_key "charging_sessions", "drivers"
  add_foreign_key "charging_sessions", "users", column: "attendant_id"
  add_foreign_key "charging_sessions", "vehicles"
  add_foreign_key "station_memberships", "charging_stations"
  add_foreign_key "station_memberships", "users"
  add_foreign_key "vehicles", "drivers"
end
