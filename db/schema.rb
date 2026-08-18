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

ActiveRecord::Schema[8.1].define(version: 2026_08_18_125926) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "event_vote_counts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "downvotes", default: 0, null: false
    t.bigint "event_id", null: false
    t.datetime "updated_at", null: false
    t.integer "upvotes", default: 0, null: false
    t.index ["event_id"], name: "index_event_vote_counts_on_event_id", unique: true
  end

  create_table "event_votes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "event_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.string "vote", null: false
    t.index ["event_id", "user_id"], name: "index_event_votes_on_event_id_and_user_id", unique: true
    t.index ["event_id"], name: "index_event_votes_on_event_id"
    t.check_constraint "vote::text = ANY (ARRAY['up'::character varying, 'down'::character varying]::text[])", name: "event_votes_vote_check"
  end

  create_table "events", force: :cascade do |t|
    t.string "billetto_id"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "image_url"
    t.datetime "starts_at"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["billetto_id"], name: "index_events_on_billetto_id", unique: true
  end

  add_foreign_key "event_vote_counts", "events"
  add_foreign_key "event_votes", "events"
end
