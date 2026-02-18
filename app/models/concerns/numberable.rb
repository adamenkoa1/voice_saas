# frozen_string_literal: true

module Numberable
  extend ActiveSupport::Concern

  included do
    before_create :generate_view_token
  end

  class_methods do
    def number_prefix
      case name
      when "Invoice" then "INV"
      when "Quote" then "Q"
      else name.upcase[0..2]
      end
    end
  end

  def generate_view_token
    self.view_token = SecureRandom.urlsafe_base64(24)
  end

  def regenerate_view_token!
    update!(view_token: SecureRandom.urlsafe_base64(24))
  end
end
