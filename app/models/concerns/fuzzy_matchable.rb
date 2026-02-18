# frozen_string_literal: true

module FuzzyMatchable
  extend ActiveSupport::Concern

  SIMILARITY_THRESHOLD = 0.3
  HIGH_CONFIDENCE_THRESHOLD = 0.8

  included do
    before_save :normalize_fields

    scope :fuzzy_search, ->(query, column: :name) {
      sanitized_query = sanitize_sql_like(query)
      where("similarity(#{column}, ?) > ?", sanitized_query, SIMILARITY_THRESHOLD)
        .order(Arel.sql("similarity(#{column}, #{connection.quote(sanitized_query)}) DESC"))
    }

    scope :fuzzy_match_name, ->(name) {
      normalized = normalize_text(name)
      fuzzy_search(normalized, column: :name_normalized)
    }

    scope :fuzzy_match_phone, ->(phone) {
      normalized = normalize_phone(phone)
      where(phone_normalized: normalized)
    }
  end

  class_methods do
    def find_or_create_by_fuzzy_match(user:, name:, **attributes)
      # First try exact match on normalized name
      normalized_name = normalize_text(name)
      client = user.clients.active.find_by(name_normalized: normalized_name)
      return { client: client, match_type: :exact } if client

      # Try fuzzy match
      matches = user.clients.active.fuzzy_match_name(normalized_name).limit(3)
      if matches.any?
        score = similarity_score(matches.first.name_normalized, normalized_name)
        if score > HIGH_CONFIDENCE_THRESHOLD
          return { client: matches.first, match_type: :fuzzy, score: score }
        else
          return { client: nil, match_type: :potential, candidates: matches, scores: matches.map { |m| similarity_score(m.name_normalized, normalized_name) } }
        end
      end

      # Create new client if no match
      new_client = user.clients.create!(name: name, **attributes)
      { client: new_client, match_type: :created }
    end

    def similarity_score(str1, str2)
      return 0 if str1.blank? || str2.blank?

      result = connection.execute(
        sanitize_sql([ "SELECT similarity(?, ?)", str1.to_s, str2.to_s ])
      )
      result.first["similarity"].to_f
    end

    def normalize_text(text)
      return nil if text.blank?

      text.to_s
          .downcase
          .gsub(/[^a-z0-9\s]/, "")
          .squish
    end

    def normalize_phone(phone)
      return nil if phone.blank?

      # Remove all non-numeric characters except +
      normalized = phone.to_s.gsub(/[^0-9+]/, "")

      # Convert UK local to international format
      normalized.gsub(/^0/, "+44")
    end
  end

  private

  def normalize_fields
    self.name_normalized = self.class.normalize_text(name)
    self.phone_normalized = self.class.normalize_phone(phone) if phone.present?
    self.email_normalized = email&.downcase&.strip
  end
end
