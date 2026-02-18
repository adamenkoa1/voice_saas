# frozen_string_literal: true

class CreateTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :team_members do |t|
      t.references :user, null: false, foreign_key: true, comment: "The team owner"
      t.references :member, null: false, foreign_key: { to_table: :users }, comment: "The team member user"

      ## Role and permissions (enum: admin, member, viewer)
      t.integer :role, default: 1, null: false
      t.jsonb :permissions, default: {}, null: false

      ## Invitation tracking
      t.string :invitation_token
      t.datetime :invitation_sent_at
      t.datetime :invitation_accepted_at
      t.string :invited_email

      ## Status
      t.boolean :active, default: true, null: false
      t.datetime :deactivated_at

      t.timestamps
    end

    add_index :team_members, [:user_id, :member_id], unique: true
    add_index :team_members, :invitation_token, unique: true, where: "invitation_token IS NOT NULL"
    add_index :team_members, [:user_id, :active]
    add_index :team_members, :role
    add_index :team_members, :permissions, using: :gin
  end
end
