# frozen_string_literal: true

class CreateQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :quotes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :client, null: false, foreign_key: true

      ## Quote identification
      t.string :quote_number, null: false

      ## Status tracking (enum: draft, sent, viewed, accepted, rejected, expired, cancelled)
      t.integer :status, default: 0, null: false
      t.datetime :sent_at
      t.datetime :viewed_at
      t.datetime :accepted_at
      t.datetime :rejected_at

      ## Dates
      t.date :issue_date, null: false
      t.date :valid_until, null: false

      ## Line items as JSONB
      t.jsonb :line_items, default: [], null: false

      ## Amounts (GBP with 2 decimal precision)
      t.decimal :subtotal, precision: 10, scale: 2, default: 0, null: false
      t.decimal :vat_amount, precision: 10, scale: 2, default: 0, null: false
      t.decimal :total, precision: 10, scale: 2, default: 0, null: false

      ## VAT details
      t.decimal :vat_rate, precision: 5, scale: 2, default: 20.0

      ## Description and notes
      t.text :description
      t.text :notes
      t.text :terms
      t.text :internal_notes
      t.text :rejection_reason

      ## Voice creation metadata
      t.boolean :created_via_voice, default: false, null: false
      t.text :transcript
      t.string :audio_url
      t.jsonb :voice_metadata, default: {}, null: false

      ## Conversion tracking
      t.references :converted_invoice, foreign_key: { to_table: :invoices }

      ## Secure viewing
      t.string :view_token
      t.integer :view_count, default: 0, null: false

      ## PDF storage
      t.string :pdf_url

      t.timestamps
    end

    add_index :quotes, [:user_id, :quote_number], unique: true
    add_index :quotes, [:user_id, :status]
    add_index :quotes, [:user_id, :issue_date]
    add_index :quotes, [:user_id, :valid_until]
    add_index :quotes, [:client_id, :status]
    add_index :quotes, :status
    add_index :quotes, :valid_until
    add_index :quotes, :view_token, unique: true, where: "view_token IS NOT NULL"
    add_index :quotes, :line_items, using: :gin
    add_index :quotes, :created_via_voice
  end
end
