# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      ## Devise - Database authenticatable
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## Devise - Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Devise - Rememberable
      t.datetime :remember_created_at

      ## Devise - Trackable
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip

      ## Devise - Confirmable
      t.string   :confirmation_token
      t.datetime :confirmed_at
      t.datetime :confirmation_sent_at
      t.string   :unconfirmed_email

      ## Business information
      t.string :business_name, null: false
      t.string :contact_name, null: false
      t.string :phone
      t.text :address
      t.string :postcode
      t.string :vat_number
      t.string :company_registration_number
      t.string :trade_type

      ## Branding
      t.string :brand_color, default: "#3B82F6"
      t.text :invoice_footer
      t.jsonb :branding_settings, default: {}, null: false

      ## Subscription
      t.integer :subscription_tier, default: 0, null: false
      t.datetime :subscription_started_at
      t.datetime :subscription_expires_at
      t.string :stripe_customer_id
      t.string :stripe_subscription_id

      ## Voice credits
      t.integer :voice_invoice_credits, default: 3, null: false
      t.integer :voice_quote_credits, default: 3, null: false
      t.integer :monthly_invoice_credits_limit, default: 3, null: false
      t.integer :monthly_quote_credits_limit, default: 3, null: false
      t.datetime :credits_reset_at

      ## Settings
      t.jsonb :chase_preferences, default: {}, null: false
      t.jsonb :invoice_defaults, default: {}, null: false
      t.jsonb :notification_settings, default: {}, null: false

      ## Integrations
      t.string :stripe_account_id
      t.string :twilio_phone_number
      t.jsonb :integrations, default: {}, null: false

      ## Sequential numbering
      t.integer :next_invoice_number, default: 1, null: false
      t.integer :next_quote_number, default: 1, null: false
      t.integer :current_invoice_year, default: 2026, null: false
      t.integer :current_quote_year, default: 2026, null: false

      t.timestamps null: false
    end

    add_index :users, :email, unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :confirmation_token, unique: true
    add_index :users, :stripe_customer_id, unique: true, where: "stripe_customer_id IS NOT NULL"
    add_index :users, :stripe_account_id, unique: true, where: "stripe_account_id IS NOT NULL"
    add_index :users, :subscription_tier
    add_index :users, :business_name
    add_index :users, :branding_settings, using: :gin
    add_index :users, :chase_preferences, using: :gin
  end
end
