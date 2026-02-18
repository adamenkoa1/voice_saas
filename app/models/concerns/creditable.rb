# frozen_string_literal: true

module Creditable
  extend ActiveSupport::Concern

  included do
    after_create :record_usage, if: :created_via_voice?
  end

  class_methods do
    def creditable_type
      name.underscore.to_sym
    end
  end

  private

  def record_usage
    action = self.class.creditable_type == :invoice ? :voice_invoice : :voice_quote
    UsageRecord.record_voice_usage!(
      user: user,
      creditable: self,
      action: action
    )
  end
end
