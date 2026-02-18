# frozen_string_literal: true

class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients do |t|
      t.references :user, null: false, foreign_key: true

      ## Client details
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.text :address
      t.string :postcode
      t.string :company_name

      ## Fuzzy matching support
      t.string :name_normalized
      t.string :phone_normalized
      t.string :email_normalized

      ## Notes and metadata
      t.text :notes
      t.jsonb :metadata, default: {}, null: false

      ## Computed stats (updated via callbacks)
      t.decimal :total_invoiced, precision: 10, scale: 2, default: 0, null: false
      t.decimal :total_paid, precision: 10, scale: 2, default: 0, null: false
      t.integer :avg_payment_days

      ## Soft delete
      t.datetime :archived_at

      t.timestamps
    end

    add_index :clients, [:user_id, :name]
    add_index :clients, [:user_id, :email]
    add_index :clients, [:user_id, :phone]
    add_index :clients, [:user_id, :name_normalized]
    add_index :clients, [:user_id, :phone_normalized]
    add_index :clients, [:user_id, :email_normalized]
    add_index :clients, :archived_at
    add_index :clients, :metadata, using: :gin

    # Trigram indexes for fuzzy matching
    reversible do |dir|
      dir.up do
        execute <<-SQL
          CREATE INDEX index_clients_on_name_trgm ON clients USING gin (name gin_trgm_ops);
          CREATE INDEX index_clients_on_name_normalized_trgm ON clients USING gin (name_normalized gin_trgm_ops);
        SQL
      end

      dir.down do
        execute <<-SQL
          DROP INDEX IF EXISTS index_clients_on_name_trgm;
          DROP INDEX IF EXISTS index_clients_on_name_normalized_trgm;
        SQL
      end
    end
  end
end
