# frozen_string_literal: true

class EnableExtensions < ActiveRecord::Migration[8.1]
  def change
    enable_extension "pg_trgm"   # For fuzzy text matching
    enable_extension "pgcrypto"  # For UUID generation
  end
end
