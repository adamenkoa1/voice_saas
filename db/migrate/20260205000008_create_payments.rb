# frozen_string_literal: true

class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      ## Payment details
      t.decimal :amount, precision: 10, scale: 2, null: false

      ## Payment method (enum: bank_transfer, cash, card, cheque, other)
      t.integer :payment_method, null: false

      t.date :payment_date, null: false
      t.string :reference
      t.text :notes

      ## Stripe tracking
      t.string :stripe_payment_id
      t.jsonb :stripe_metadata, default: {}, null: false

      t.timestamps
    end

    add_index :payments, [:invoice_id, :payment_date]
    add_index :payments, [:user_id, :payment_date]
    add_index :payments, :stripe_payment_id, unique: true, where: "stripe_payment_id IS NOT NULL"
  end
end
