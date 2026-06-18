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

ActiveRecord::Schema[8.1].define(version: 2026_06_11_120001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "campaigns", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.datetime "ends_at"
    t.integer "goal_cents", default: 0, null: false
    t.string "slug", null: false
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_campaigns_on_slug", unique: true
    t.index ["status"], name: "index_campaigns_on_status"
  end

  create_table "donations", force: :cascade do |t|
    t.integer "amount_cents", null: false
    t.boolean "anonymous", default: false, null: false
    t.bigint "campaign_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "usd", null: false
    t.text "dedication"
    t.integer "donation_type", default: 0, null: false
    t.string "donor_email", null: false
    t.string "donor_name", null: false
    t.integer "status", default: 0, null: false
    t.string "stripe_checkout_session_id"
    t.string "stripe_invoice_id"
    t.string "stripe_payment_intent_id"
    t.bigint "subscription_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["campaign_id"], name: "index_donations_on_campaign_id"
    t.index ["donor_email"], name: "index_donations_on_donor_email"
    t.index ["status"], name: "index_donations_on_status"
    t.index ["stripe_checkout_session_id"], name: "index_donations_on_stripe_checkout_session_id", unique: true
    t.index ["stripe_invoice_id"], name: "index_donations_on_stripe_invoice_id", unique: true
    t.index ["subscription_id"], name: "index_donations_on_subscription_id"
    t.index ["user_id"], name: "index_donations_on_user_id"
  end

  create_table "receipts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "donation_id", null: false
    t.datetime "issued_at", null: false
    t.string "receipt_number", null: false
    t.datetime "updated_at", null: false
    t.index ["donation_id"], name: "index_receipts_on_donation_id"
    t.index ["receipt_number"], name: "index_receipts_on_receipt_number", unique: true
  end

  create_table "subscriptions", force: :cascade do |t|
    t.integer "amount_cents", null: false
    t.bigint "campaign_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "usd", null: false
    t.string "donor_email", null: false
    t.string "donor_name", null: false
    t.integer "interval", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.string "stripe_customer_id", null: false
    t.string "stripe_subscription_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["campaign_id"], name: "index_subscriptions_on_campaign_id"
    t.index ["donor_email"], name: "index_subscriptions_on_donor_email"
    t.index ["status"], name: "index_subscriptions_on_status"
    t.index ["stripe_customer_id"], name: "index_subscriptions_on_stripe_customer_id"
    t.index ["stripe_subscription_id"], name: "index_subscriptions_on_stripe_subscription_id", unique: true
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.string "stripe_customer_id"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "donations", "campaigns"
  add_foreign_key "donations", "subscriptions"
  add_foreign_key "donations", "users"
  add_foreign_key "receipts", "donations"
  add_foreign_key "subscriptions", "campaigns"
  add_foreign_key "subscriptions", "users"
end
