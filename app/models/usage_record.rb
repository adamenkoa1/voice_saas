# frozen_string_literal: true

class UsageRecord < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :creditable, polymorphic: true, optional: true

  # Enums
  enum :action, {
    voice_invoice: 0,
    voice_quote: 1,
    manual_invoice: 2,
    manual_quote: 3,
    credit_purchase: 4,
    credit_reset: 5,
    subscription_change: 6
  }, prefix: true

  # Validations
  validates :action, presence: true
  validates :credits_balance_after, presence: true,
            numericality: { greater_than_or_equal_to: 0 }
  validates :billing_period_start, :billing_period_end, presence: true
  validate :billing_period_valid

  # Scopes
  scope :voice_actions, -> { where(action: [ :voice_invoice, :voice_quote ]) }
  scope :in_billing_period, ->(date) {
    where("billing_period_start <= ? AND billing_period_end >= ?", date, date)
  }
  scope :this_month, -> {
    where(
      billing_period_start: Date.current.beginning_of_month,
      billing_period_end: Date.current.end_of_month
    )
  }
  scope :this_year, -> {
    where(created_at: Date.current.beginning_of_year..Date.current.end_of_year)
  }
  scope :ordered, -> { order(created_at: :desc) }

  # Callbacks
  before_validation :set_billing_period, on: :create

  # Class methods
  def self.record_voice_usage!(user:, creditable:, action:)
    credits_column = action == :voice_invoice ? :voice_invoice_credits : :voice_quote_credits

    user.with_lock do
      # Deduct credit (unless unlimited)
      unless user.unlimited_credits?
        user.decrement!(credits_column) if user.send(credits_column).positive?
      end

      create!(
        user: user,
        action: action,
        creditable: creditable,
        credits_used: 1,
        credits_balance_after: [ user.send(credits_column), 0 ].max,
        metadata: {
          voice_duration_seconds: creditable.voice_metadata["duration_seconds"],
          transcript_length: creditable.transcript&.length
        }.compact
      )
    end
  end

  def self.record_credit_reset!(user:)
    create!(
      user: user,
      action: :credit_reset,
      credits_used: 0,
      credits_balance_after: user.voice_invoice_credits,
      metadata: {
        invoice_credits: user.voice_invoice_credits,
        quote_credits: user.voice_quote_credits
      }
    )
  end

  def self.record_subscription_change!(user:, old_tier:, new_tier:)
    create!(
      user: user,
      action: :subscription_change,
      credits_used: 0,
      credits_balance_after: user.voice_invoice_credits,
      metadata: {
        old_tier: old_tier,
        new_tier: new_tier
      }
    )
  end

  def self.monthly_stats(user, month: Date.current)
    records = user.usage_records
                  .where(
                    billing_period_start: month.beginning_of_month,
                    billing_period_end: month.end_of_month
                  )

    {
      voice_invoices: records.action_voice_invoice.count,
      voice_quotes: records.action_voice_quote.count,
      total_credits_used: records.voice_actions.sum(:credits_used),
      period_start: month.beginning_of_month,
      period_end: month.end_of_month
    }
  end

  private

  def billing_period_valid
    return unless billing_period_start && billing_period_end

    if billing_period_end < billing_period_start
      errors.add(:billing_period_end, "must be after start")
    end
  end

  def set_billing_period
    self.billing_period_start ||= Date.current.beginning_of_month
    self.billing_period_end ||= Date.current.end_of_month
  end
end
