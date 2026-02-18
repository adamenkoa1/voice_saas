# frozen_string_literal: true

class User < ApplicationRecord
  # Devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :trackable

  # Associations
  has_many :clients, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :quotes, dependent: :destroy
  has_many :usage_records, dependent: :destroy
  has_many :payments, dependent: :destroy

  # Team relationships
  has_many :team_memberships, class_name: "TeamMember", foreign_key: :user_id, dependent: :destroy
  has_many :team_members_users, through: :team_memberships, source: :member
  has_many :member_of_teams, class_name: "TeamMember", foreign_key: :member_id, dependent: :destroy
  has_many :teams, through: :member_of_teams, source: :user

  # Active Storage
  has_one_attached :logo
  has_one_attached :signature

  # Enums
  enum :subscription_tier, { free: 0, starter: 1, pro: 2, team: 3 }, prefix: true

  # Validations
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :business_name, presence: true, length: { maximum: 255 }
  validates :contact_name, presence: true, length: { maximum: 255 }
  validates :phone, length: { maximum: 20 }, allow_blank: true
  validates :postcode,
            format: {
              with: /\A[A-Z]{1,2}\d[A-Z\d]? ?\d[A-Z]{2}\z/i,
              message: "must be a valid UK postcode"
            },
            allow_blank: true
  validates :vat_number,
            format: {
              with: /\AGB\d{9}\z|\AGB\d{12}\z|\AGBGD\d{3}\z|\AGBHA\d{3}\z/i,
              message: "must be a valid UK VAT number"
            },
            allow_blank: true
  validates :voice_invoice_credits, :voice_quote_credits,
            numericality: { greater_than_or_equal_to: 0 }
  validates :next_invoice_number, :next_quote_number,
            numericality: { greater_than: 0 }

  # Scopes
  scope :with_active_subscription, -> {
    where(subscription_tier: [ :starter, :pro, :team ])
      .where("subscription_expires_at > ?", Time.current)
  }
  scope :needing_credit_reset, -> {
    where("credits_reset_at < ?", 1.month.ago)
  }

  # Callbacks
  before_validation :set_default_credits, on: :create

  # Tier configuration
  TIER_CONFIG = {
    free: { voice_invoice: 3, voice_quote: 3, team_members: 0 },
    starter: { voice_invoice: 30, voice_quote: 10, team_members: 0 },
    pro: { voice_invoice: 60, voice_quote: 20, team_members: 3 },
    team: { voice_invoice: 150, voice_quote: 50, team_members: 5 }
  }.freeze

  # Instance methods
  def can_create_voice_invoice?
    voice_invoice_credits.positive? || unlimited_credits?
  end

  def can_create_voice_quote?
    voice_quote_credits.positive? || unlimited_credits?
  end

  def unlimited_credits?
    subscription_tier_pro? || subscription_tier_team?
  end

  def deduct_invoice_credit!
    return if unlimited_credits?

    with_lock do
      decrement!(:voice_invoice_credits) if voice_invoice_credits.positive?
    end
  end

  def deduct_quote_credit!
    return if unlimited_credits?

    with_lock do
      decrement!(:voice_quote_credits) if voice_quote_credits.positive?
    end
  end

  def generate_invoice_number
    current_year = Date.current.year
    reset_numbering_if_new_year!(current_year, :invoice)

    number = format("INV-%04d-%03d", current_year, next_invoice_number)
    increment!(:next_invoice_number)
    number
  end

  def generate_quote_number
    current_year = Date.current.year
    reset_numbering_if_new_year!(current_year, :quote)

    number = format("Q-%04d-%03d", current_year, next_quote_number)
    increment!(:next_quote_number)
    number
  end

  def reset_monthly_credits!
    config = TIER_CONFIG[subscription_tier.to_sym] || TIER_CONFIG[:free]
    update!(
      voice_invoice_credits: config[:voice_invoice],
      voice_quote_credits: config[:voice_quote],
      credits_reset_at: Time.current
    )
  end

  def max_team_members
    TIER_CONFIG[subscription_tier.to_sym][:team_members]
  end

  def can_add_team_member?
    return false unless subscription_tier_pro? || subscription_tier_team?

    team_memberships.active.count < max_team_members
  end

  def outstanding_amount
    invoices.outstanding.sum(:total)
  end

  def default_payment_terms_days
    invoice_defaults["payment_terms_days"] || 30
  end

  def default_vat_rate
    invoice_defaults["vat_rate"] || 20.0
  end

  private

  def set_default_credits
    config = TIER_CONFIG[subscription_tier.to_sym] || TIER_CONFIG[:free]
    self.voice_invoice_credits ||= config[:voice_invoice]
    self.voice_quote_credits ||= config[:voice_quote]
    self.monthly_invoice_credits_limit ||= config[:voice_invoice]
    self.monthly_quote_credits_limit ||= config[:voice_quote]
    self.credits_reset_at ||= Time.current
  end

  def reset_numbering_if_new_year!(year, type)
    year_column = :"current_#{type}_year"
    return if send(year_column) == year

    update_columns(year_column => year, :"next_#{type}_number" => 1)
  end
end
