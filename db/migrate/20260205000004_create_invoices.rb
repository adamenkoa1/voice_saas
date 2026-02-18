# frozen_string_literal: true

class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :user, null: false, foreign_key: true
      t.references :client, null: false, foreign_key: true

      ## Invoice identification
      t.string :invoice_number, null: false

      ## Status tracking (enum: draft, sent, viewed, paid, overdue, cancelled)
      t.integer :status, default: 0, null: false
      t.datetime :sent_at
      t.datetime :viewed_at
      t.datetime :paid_at

      ## Dates
      t.date :issue_date, null: false
      t.date :due_date, null: false

      ## Line items as JSONB
      ## Format: [{ description: "Labour", quantity: 8, unit_price: 45.00, vat_rate: 20.0 }, ...]
      t.jsonb :line_items, default: [], null: false

      ## Amounts (GBP with 2 decimal precision)
      t.decimal :subtotal, precision: 10, scale: 2, default: 0, null: false
      t.decimal :vat_amount, precision: 10, scale: 2, default: 0, null: false
      t.decimal :total, precision: 10, scale: 2, default: 0, null: false
      t.decimal :amount_paid, precision: 10, scale: 2, default: 0, null: false

      ## VAT details
      t.decimal :vat_rate, precision: 5, scale: 2, default: 20.0

      ## Payment details
      t.string :payment_method
      t.text :payment_reference
      t.string :payment_link
      t.jsonb :bank_details, default: {}, null: false

      ## Notes and terms
      t.text :notes
      t.text :terms
      t.text :internal_notes

      ## Voice creation metadata
      t.boolean :created_via_voice, default: false, null: false
      t.text :transcript
      t.string :audio_url
      t.jsonb :voice_metadata, default: {}, null: false

      ## Chase/reminder tracking
      t.integer :reminder_count, default: 0, null: false
      t.datetime :last_reminder_sent_at
      t.datetime :next_reminder_scheduled_at
      t.boolean :chase_enabled, default: true, null: false

      ## Secure viewing
      t.string :view_token
      t.integer :view_count, default: 0, null: false

      ## PDF storage
      t.string :pdf_url

      t.timestamps
    end

    add_index :invoices, [:user_id, :invoice_number], unique: true
    add_index :invoices, [:user_id, :status]
    add_index :invoices, [:user_id, :issue_date]
    add_index :invoices, [:user_id, :due_date]
    add_index :invoices, [:client_id, :status]
    add_index :invoices, :status
    add_index :invoices, :due_date
    add_index :invoices, :view_token, unique: true, where: "view_token IS NOT NULL"
    add_index :invoices, :next_reminder_scheduled_at, where: "status IN (1, 2)"
    add_index :invoices, :line_items, using: :gin
    add_index :invoices, :created_via_voice
  end
end
