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

ActiveRecord::Schema[8.1].define(version: 2026_02_27_185015) do
  create_table "car_positions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "driver_id", null: false
    t.datetime "recorded_at"
    t.integer "session_id", null: false
    t.datetime "updated_at", null: false
    t.float "x"
    t.float "y"
    t.float "z"
    t.index ["driver_id"], name: "index_car_positions_on_driver_id"
    t.index ["session_id", "driver_id"], name: "index_car_positions_on_session_id_and_driver_id", unique: true
    t.index ["session_id"], name: "index_car_positions_on_session_id"
  end

  create_table "circuits", force: :cascade do |t|
    t.integer "api_key"
    t.string "country"
    t.datetime "created_at", null: false
    t.string "name"
    t.string "short_name"
    t.text "svg_data"
    t.text "track_coordinates_json"
    t.datetime "updated_at", null: false
    t.index ["api_key"], name: "index_circuits_on_api_key", unique: true
  end

  create_table "drivers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "full_name"
    t.string "headshot_url"
    t.string "name_acronym"
    t.integer "number"
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_drivers_on_team_id"
  end

  create_table "race_control_messages", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.integer "driver_number"
    t.string "flag"
    t.integer "lap_number"
    t.text "message"
    t.datetime "recorded_at"
    t.string "scope"
    t.integer "sector"
    t.integer "session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id", "recorded_at"], name: "index_race_control_messages_on_session_id_and_recorded_at"
    t.index ["session_id"], name: "index_race_control_messages_on_session_id"
  end

  create_table "races", force: :cascade do |t|
    t.integer "api_meeting_key"
    t.integer "circuit_id", null: false
    t.datetime "created_at", null: false
    t.date "end_date"
    t.string "name"
    t.string "official_name"
    t.integer "season_id", null: false
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["api_meeting_key"], name: "index_races_on_api_meeting_key", unique: true
    t.index ["circuit_id"], name: "index_races_on_circuit_id"
    t.index ["season_id"], name: "index_races_on_season_id"
  end

  create_table "seasons", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "year"
    t.index ["year"], name: "index_seasons_on_year", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "api_session_key"
    t.datetime "created_at", null: false
    t.datetime "end_date"
    t.integer "race_id", null: false
    t.string "session_type"
    t.datetime "start_date"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["api_session_key"], name: "index_sessions_on_api_session_key", unique: true
    t.index ["race_id"], name: "index_sessions_on_race_id"
  end

  create_table "team_radios", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "driver_id", null: false
    t.datetime "recorded_at"
    t.string "recording_url"
    t.integer "session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["driver_id"], name: "index_team_radios_on_driver_id"
    t.index ["session_id", "recorded_at"], name: "index_team_radios_on_session_id_and_recorded_at"
    t.index ["session_id"], name: "index_team_radios_on_session_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "colour"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "timing_entries", force: :cascade do |t|
    t.string "best_lap_time"
    t.datetime "created_at", null: false
    t.integer "driver_id", null: false
    t.string "gap_to_leader"
    t.string "interval"
    t.string "last_lap_time"
    t.integer "pit_stop_count"
    t.integer "position"
    t.boolean "sector_1_pb"
    t.boolean "sector_1_sb"
    t.string "sector_1_time"
    t.boolean "sector_2_pb"
    t.boolean "sector_2_sb"
    t.string "sector_2_time"
    t.boolean "sector_3_pb"
    t.boolean "sector_3_sb"
    t.string "sector_3_time"
    t.integer "session_id", null: false
    t.float "speed_trap"
    t.integer "tire_age"
    t.string "tire_compound"
    t.datetime "updated_at", null: false
    t.index ["driver_id"], name: "index_timing_entries_on_driver_id"
    t.index ["session_id", "driver_id"], name: "index_timing_entries_on_session_id_and_driver_id", unique: true
    t.index ["session_id"], name: "index_timing_entries_on_session_id"
  end

  create_table "weather_snapshots", force: :cascade do |t|
    t.float "air_temperature"
    t.datetime "created_at", null: false
    t.float "humidity"
    t.float "pressure"
    t.integer "rainfall"
    t.datetime "recorded_at"
    t.integer "session_id", null: false
    t.float "track_temperature"
    t.datetime "updated_at", null: false
    t.integer "wind_direction"
    t.float "wind_speed"
    t.index ["session_id", "recorded_at"], name: "index_weather_snapshots_on_session_id_and_recorded_at"
    t.index ["session_id"], name: "index_weather_snapshots_on_session_id"
  end

  add_foreign_key "car_positions", "drivers"
  add_foreign_key "car_positions", "sessions"
  add_foreign_key "drivers", "teams"
  add_foreign_key "race_control_messages", "sessions"
  add_foreign_key "races", "circuits"
  add_foreign_key "races", "seasons"
  add_foreign_key "sessions", "races"
  add_foreign_key "team_radios", "drivers"
  add_foreign_key "team_radios", "sessions"
  add_foreign_key "timing_entries", "drivers"
  add_foreign_key "timing_entries", "sessions"
  add_foreign_key "weather_snapshots", "sessions"
end
