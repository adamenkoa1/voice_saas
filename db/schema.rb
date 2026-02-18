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

ActiveRecord::Schema[8.1].define(version: 2026_02_06_090459) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"
  enable_extension "pgcrypto"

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

  create_table "clients", force: :cascade do |t|
    t.text "address"
    t.datetime "archived_at"
    t.integer "avg_payment_days"
    t.string "company_name"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "email_normalized"
    t.jsonb "metadata", default: {}, null: false
    t.string "name", null: false
    t.string "name_normalized"
    t.text "notes"
    t.string "phone"
    t.string "phone_normalized"
    t.string "postcode"
    t.decimal "total_invoiced", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "total_paid", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["archived_at"], name: "index_clients_on_archived_at"
    t.index ["metadata"], name: "index_clients_on_metadata", using: :gin
    t.index ["name"], name: "index_clients_on_name_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["name_normalized"], name: "index_clients_on_name_normalized_trgm", opclass: :gin_trgm_ops, using: :gin
    t.index ["user_id", "email"], name: "index_clients_on_user_id_and_email"
    t.index ["user_id", "email_normalized"], name: "index_clients_on_user_id_and_email_normalized"
    t.index ["user_id", "name"], name: "index_clients_on_user_id_and_name"
    t.index ["user_id", "name_normalized"], name: "index_clients_on_user_id_and_name_normalized"
    t.index ["user_id", "phone"], name: "index_clients_on_user_id_and_phone"
    t.index ["user_id", "phone_normalized"], name: "index_clients_on_user_id_and_phone_normalized"
    t.index ["user_id"], name: "index_clients_on_user_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.decimal "amount_paid", precision: 10, scale: 2, default: "0.0", null: false
    t.string "audio_url"
    t.jsonb "bank_details", default: {}, null: false
    t.boolean "chase_enabled", default: true, null: false
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.boolean "created_via_voice", default: false, null: false
    t.date "due_date", null: false
    t.text "internal_notes"
    t.string "invoice_number", null: false
    t.date "issue_date", null: false
    t.datetime "last_reminder_sent_at"
    t.jsonb "line_items", default: [], null: false
    t.datetime "next_reminder_scheduled_at"
    t.text "notes"
    t.datetime "paid_at"
    t.string "payment_link"
    t.string "payment_method"
    t.text "payment_reference"
    t.string "pdf_url"
    t.integer "reminder_count", default: 0, null: false
    t.datetime "sent_at"
    t.integer "status", default: 0, null: false
    t.decimal "subtotal", precision: 10, scale: 2, default: "0.0", null: false
    t.text "terms"
    t.decimal "total", precision: 10, scale: 2, default: "0.0", null: false
    t.text "transcript"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.decimal "vat_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "vat_rate", precision: 5, scale: 2, default: "20.0"
    t.integer "view_count", default: 0, null: false
    t.string "view_token"
    t.datetime "viewed_at"
    t.jsonb "voice_metadata", default: {}, null: false
    t.index ["client_id", "status"], name: "index_invoices_on_client_id_and_status"
    t.index ["client_id"], name: "index_invoices_on_client_id"
    t.index ["created_via_voice"], name: "index_invoices_on_created_via_voice"
    t.index ["due_date"], name: "index_invoices_on_due_date"
    t.index ["line_items"], name: "index_invoices_on_line_items", using: :gin
    t.index ["next_reminder_scheduled_at"], name: "index_invoices_on_next_reminder_scheduled_at", where: "(status = ANY (ARRAY[1, 2]))"
    t.index ["status"], name: "index_invoices_on_status"
    t.index ["user_id", "due_date"], name: "index_invoices_on_user_id_and_due_date"
    t.index ["user_id", "invoice_number"], name: "index_invoices_on_user_id_and_invoice_number", unique: true
    t.index ["user_id", "issue_date"], name: "index_invoices_on_user_id_and_issue_date"
    t.index ["user_id", "status"], name: "index_invoices_on_user_id_and_status"
    t.index ["user_id"], name: "index_invoices_on_user_id"
    t.index ["view_token"], name: "index_invoices_on_view_token", unique: true, where: "(view_token IS NOT NULL)"
  end

  create_table "payments", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.bigint "invoice_id", null: false
    t.text "notes"
    t.date "payment_date", null: false
    t.integer "payment_method", null: false
    t.string "reference"
    t.jsonb "stripe_metadata", default: {}, null: false
    t.string "stripe_payment_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["invoice_id", "payment_date"], name: "index_payments_on_invoice_id_and_payment_date"
    t.index ["invoice_id"], name: "index_payments_on_invoice_id"
    t.index ["stripe_payment_id"], name: "index_payments_on_stripe_payment_id", unique: true, where: "(stripe_payment_id IS NOT NULL)"
    t.index ["user_id", "payment_date"], name: "index_payments_on_user_id_and_payment_date"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.datetime "accepted_at"
    t.string "audio_url"
    t.bigint "client_id", null: false
    t.bigint "converted_invoice_id"
    t.datetime "created_at", null: false
    t.boolean "created_via_voice", default: false, null: false
    t.text "description"
    t.text "internal_notes"
    t.date "issue_date", null: false
    t.jsonb "line_items", default: [], null: false
    t.text "notes"
    t.string "pdf_url"
    t.string "quote_number", null: false
    t.datetime "rejected_at"
    t.text "rejection_reason"
    t.datetime "sent_at"
    t.integer "status", default: 0, null: false
    t.decimal "subtotal", precision: 10, scale: 2, default: "0.0", null: false
    t.text "terms"
    t.decimal "total", precision: 10, scale: 2, default: "0.0", null: false
    t.text "transcript"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.date "valid_until", null: false
    t.decimal "vat_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "vat_rate", precision: 5, scale: 2, default: "20.0"
    t.integer "view_count", default: 0, null: false
    t.string "view_token"
    t.datetime "viewed_at"
    t.jsonb "voice_metadata", default: {}, null: false
    t.index ["client_id", "status"], name: "index_quotes_on_client_id_and_status"
    t.index ["client_id"], name: "index_quotes_on_client_id"
    t.index ["converted_invoice_id"], name: "index_quotes_on_converted_invoice_id"
    t.index ["created_via_voice"], name: "index_quotes_on_created_via_voice"
    t.index ["line_items"], name: "index_quotes_on_line_items", using: :gin
    t.index ["status"], name: "index_quotes_on_status"
    t.index ["user_id", "issue_date"], name: "index_quotes_on_user_id_and_issue_date"
    t.index ["user_id", "quote_number"], name: "index_quotes_on_user_id_and_quote_number", unique: true
    t.index ["user_id", "status"], name: "index_quotes_on_user_id_and_status"
    t.index ["user_id", "valid_until"], name: "index_quotes_on_user_id_and_valid_until"
    t.index ["user_id"], name: "index_quotes_on_user_id"
    t.index ["valid_until"], name: "index_quotes_on_valid_until"
    t.index ["view_token"], name: "index_quotes_on_view_token", unique: true, where: "(view_token IS NOT NULL)"
  end

  create_table "team_members", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "deactivated_at"
    t.datetime "invitation_accepted_at"
    t.datetime "invitation_sent_at"
    t.string "invitation_token"
    t.string "invited_email"
    t.bigint "member_id", null: false, comment: "The team member user"
    t.jsonb "permissions", default: {}, null: false
    t.integer "role", default: 1, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false, comment: "The team owner"
    t.index ["invitation_token"], name: "index_team_members_on_invitation_token", unique: true, where: "(invitation_token IS NOT NULL)"
    t.index ["member_id"], name: "index_team_members_on_member_id"
    t.index ["permissions"], name: "index_team_members_on_permissions", using: :gin
    t.index ["role"], name: "index_team_members_on_role"
    t.index ["user_id", "active"], name: "index_team_members_on_user_id_and_active"
    t.index ["user_id", "member_id"], name: "index_team_members_on_user_id_and_member_id", unique: true
    t.index ["user_id"], name: "index_team_members_on_user_id"
  end

  create_table "usage_records", force: :cascade do |t|
    t.integer "action", null: false
    t.date "billing_period_end", null: false
    t.date "billing_period_start", null: false
    t.decimal "cost", precision: 8, scale: 4
    t.datetime "created_at", null: false
    t.bigint "creditable_id"
    t.string "creditable_type"
    t.integer "credits_balance_after", null: false
    t.integer "credits_used", default: 0, null: false
    t.jsonb "metadata", default: {}, null: false
    t.decimal "price", precision: 8, scale: 2
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["created_at"], name: "index_usage_records_on_created_at"
    t.index ["creditable_type", "creditable_id"], name: "index_usage_records_on_creditable_type_and_creditable_id"
    t.index ["metadata"], name: "index_usage_records_on_metadata", using: :gin
    t.index ["user_id", "action"], name: "index_usage_records_on_user_id_and_action"
    t.index ["user_id", "billing_period_start", "billing_period_end"], name: "index_usage_records_on_user_and_billing_period"
    t.index ["user_id"], name: "index_usage_records_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.text "address"
    t.string "brand_color", default: "#3B82F6"
    t.jsonb "branding_settings", default: {}, null: false
    t.string "business_name", null: false
    t.jsonb "chase_preferences", default: {}, null: false
    t.string "company_registration_number"
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.string "contact_name", null: false
    t.datetime "created_at", null: false
    t.datetime "credits_reset_at"
    t.integer "current_invoice_year", default: 2026, null: false
    t.integer "current_quote_year", default: 2026, null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.jsonb "integrations", default: {}, null: false
    t.jsonb "invoice_defaults", default: {}, null: false
    t.text "invoice_footer"
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.integer "monthly_invoice_credits_limit", default: 3, null: false
    t.integer "monthly_quote_credits_limit", default: 3, null: false
    t.integer "next_invoice_number", default: 1, null: false
    t.integer "next_quote_number", default: 1, null: false
    t.jsonb "notification_settings", default: {}, null: false
    t.string "phone"
    t.string "postcode"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.string "stripe_account_id"
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.datetime "subscription_expires_at"
    t.datetime "subscription_started_at"
    t.integer "subscription_tier", default: 0, null: false
    t.string "trade_type"
    t.string "twilio_phone_number"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.string "vat_number"
    t.integer "voice_invoice_credits", default: 3, null: false
    t.integer "voice_quote_credits", default: 3, null: false
    t.index ["branding_settings"], name: "index_users_on_branding_settings", using: :gin
    t.index ["business_name"], name: "index_users_on_business_name"
    t.index ["chase_preferences"], name: "index_users_on_chase_preferences", using: :gin
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["stripe_account_id"], name: "index_users_on_stripe_account_id", unique: true, where: "(stripe_account_id IS NOT NULL)"
    t.index ["stripe_customer_id"], name: "index_users_on_stripe_customer_id", unique: true, where: "(stripe_customer_id IS NOT NULL)"
    t.index ["subscription_tier"], name: "index_users_on_subscription_tier"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "clients", "users"
  add_foreign_key "invoices", "clients"
  add_foreign_key "invoices", "users"
  add_foreign_key "payments", "invoices"
  add_foreign_key "payments", "users"
  add_foreign_key "quotes", "clients"
  add_foreign_key "quotes", "invoices", column: "converted_invoice_id"
  add_foreign_key "quotes", "users"
  add_foreign_key "team_members", "users"
  add_foreign_key "team_members", "users", column: "member_id"
  add_foreign_key "usage_records", "users"
end
