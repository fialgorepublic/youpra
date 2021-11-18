# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2021_11_16_133828) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "advertises", force: :cascade do |t|
    t.string "business_name"
    t.string "vat_no"
    t.string "competation_name"
    t.string "website"
    t.string "banner"
    t.text "further_detail"
    t.integer "game_id"
    t.integer "plan_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "approved", default: false
  end

  create_table "bank_details", force: :cascade do |t|
    t.string "name"
    t.string "branch"
    t.string "account_no"
    t.string "references"
    t.string "others"
    t.integer "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "account_name"
  end

  create_table "games", force: :cascade do |t|
    t.string "playing_purpose"
    t.string "player_contribution"
    t.string "amount"
    t.string "pay_option"
    t.string "sponsor_pay_option"
    t.string "pay_option_type"
    t.string "other_contribution"
    t.string "prize_split"
    t.string "tie_prize"
    t.string "entry_fee"
    t.text "collect_from_sponsor"
    t.string "advertise_brand"
    t.string "sponsor_detail_option"
    t.boolean "sponsored_game", default: false
    t.boolean "preload_games"
    t.integer "preload_game_id"
    t.integer "user_id"
    t.integer "organizer_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "sport_id"
    t.bigint "league_id"
    t.index ["league_id"], name: "index_games_on_league_id"
    t.index ["sport_id"], name: "index_games_on_sport_id"
  end

  create_table "leagues", force: :cascade do |t|
    t.string "name", null: false
    t.string "gs_id"
    t.string "gs_gid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "sport_id"
  end

  create_table "match_results", force: :cascade do |t|
    t.integer "home_team"
    t.integer "away_team"
    t.integer "actual_result"
    t.integer "bat_first"
    t.integer "match_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "matches", force: :cascade do |t|
    t.date "start_date"
    t.datetime "start_time"
    t.string "vanue"
    t.boolean "game_start", default: false
    t.string "duration"
    t.string "prediction_link"
    t.string "category"
    t.integer "away_team_id"
    t.integer "game_type"
    t.integer "home_team_id"
    t.integer "game_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "match_status"
    t.integer "match_time"
    t.boolean "winner_informed", default: false
    t.string "link_code"
    t.index ["link_code"], name: "index_matches_on_link_code", unique: true
  end

  create_table "payments", force: :cascade do |t|
    t.string "yoco_request_id"
    t.string "yoco_response_id"
    t.text "yoco_detail"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "paymentable_type"
    t.bigint "paymentable_id"
    t.index ["paymentable_type", "paymentable_id"], name: "index_payments_on_paymentable_type_and_paymentable_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.string "price"
    t.integer "no_of_users"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "players", force: :cascade do |t|
    t.string "name"
    t.string "country"
    t.string "country_flag"
    t.bigint "match_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["match_id"], name: "index_players_on_match_id"
  end

  create_table "predictions", force: :cascade do |t|
    t.integer "match_id"
    t.integer "user_id"
    t.integer "home_score"
    t.integer "away_score"
    t.integer "predicted_result"
    t.integer "ranking"
    t.float "points"
    t.boolean "payment_status", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_one_id"
    t.bigint "player_two_id"
    t.string "claim_code"
    t.index ["player_one_id"], name: "index_predictions_on_player_one_id"
    t.index ["player_two_id"], name: "index_predictions_on_player_two_id"
  end

  create_table "preload_games", force: :cascade do |t|
    t.string "home_team"
    t.string "away_team"
    t.date "match_date"
    t.datetime "match_time"
    t.string "match_id"
    t.string "venue"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "league_id"
    t.bigint "sport_id"
    t.string "home_team_logo"
    t.string "away_team_logo"
    t.index ["league_id"], name: "index_preload_games_on_league_id"
    t.index ["sport_id"], name: "index_preload_games_on_sport_id"
  end

  create_table "prizes", force: :cascade do |t|
    t.string "tie_type"
    t.string "tie_note"
    t.string "split_type"
    t.string "split_detail"
    t.integer "game_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sports", force: :cascade do |t|
    t.string "name"
    t.string "short_name"
    t.integer "sport_type"
    t.string "image"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "teams", force: :cascade do |t|
    t.string "title"
    t.string "name"
    t.string "team_color"
    t.string "team_letters"
    t.string "logo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "type_three_details", force: :cascade do |t|
    t.integer "actual_points_awarded"
    t.bigint "player_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_type_three_details_on_player_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "surname"
    t.string "email"
    t.string "contact_no"
    t.string "business_name"
    t.string "competition_name"
    t.integer "game_id"
    t.integer "predictor_id"
    t.integer "sponsor_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.index ["email"], name: "index_users_on_email"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

end
