# frozen_string_literal: true

class CreateUsageRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :usage_records do |t|
      t.references :user, null: false, foreign_key: true

      ## Action type (enum: voice_invoice, voice_quote, manual_invoice, manual_quote,
      ##              credit_purchase, credit_reset, subscription_change)
      t.integer :action, null: false

      ## Credit changes
      t.integer :credits_used, default: 0, null: false
      t.integer :credits_balance_after, null: false

      ## Polymorphic reference to creditable (invoice or quote)
      t.string :creditable_type
      t.bigint :creditable_id

      ## Billing period tracking
      t.date :billing_period_start, null: false
      t.date :billing_period_end, null: false

      ## Cost tracking
      t.decimal :cost, precision: 8, scale: 4
      t.decimal :price, precision: 8, scale: 2

      ## Metadata
      t.jsonb :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :usage_records, [:user_id, :action]
    add_index :usage_records, [:user_id, :billing_period_start, :billing_period_end],
              name: "index_usage_records_on_user_and_billing_period"
    add_index :usage_records, [:creditable_type, :creditable_id]
    add_index :usage_records, :created_at
    add_index :usage_records, :metadata, using: :gin
  end
end
