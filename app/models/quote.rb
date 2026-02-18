# frozen_string_literal: true

class Quote < ApplicationRecord
  include Numberable
  include Creditable
  include LineItemCalculable

  # Associations
  belongs_to :user
  belongs_to :client
  belongs_to :converted_invoice, class_name: "Invoice", optional: true

  # Active Storage
  has_one_attached :pdf
  has_one_attached :audio

  # Enums
  enum :status, {
    draft: 0,
    sent: 1,
    viewed: 2,
    accepted: 3,
    rejected: 4,
    expired: 5,
    cancelled: 6
  }, prefix: true

  # Validations
  validates :quote_number, presence: true, uniqueness: { scope: :user_id }
  validates :issue_date, presence: true
  validates :valid_until, presence: true
  validates :subtotal, :vat_amount, :total,
            numericality: { greater_than_or_equal_to: 0 }
  validates :line_items, presence: true, on: :update
  validate :valid_until_after_issue_date

  # Scopes
  scope :draft, -> { status_draft }
  scope :pending, -> { where(status: [ :sent, :viewed ]) }
  scope :accepted, -> { status_accepted }
  scope :rejected, -> { status_rejected }
  scope :expiring_soon, -> {
    where(status: [ :sent, :viewed ])
      .where("valid_until <= ?", 3.days.from_now)
      .where("valid_until >= ?", Date.current)
  }
  scope :expired_candidates, -> {
    where(status: [ :sent, :viewed ])
      .where("valid_until < ?", Date.current)
  }
  scope :created_via_voice, -> { where(created_via_voice: true) }
  scope :ordered, -> { order(issue_date: :desc) }
  scope :recent, -> { order(created_at: :desc).limit(10) }

  # Callbacks
  before_validation :set_quote_number, on: :create
  before_validation :set_default_dates, on: :create

  # Instance methods
  def mark_as_sent!
    update!(status: :sent, sent_at: Time.current)
  end

  def mark_as_viewed!
    return unless status_sent?

    update!(status: :viewed, viewed_at: Time.current)
    increment!(:view_count)
  end

  def accept!
    return false unless can_accept?

    update!(status: :accepted, accepted_at: Time.current)
  end

  def reject!(reason: nil)
    return false unless can_reject?

    update!(
      status: :rejected,
      rejected_at: Time.current,
      rejection_reason: reason
    )
  end

  def expire!
    return unless can_expire?

    update!(status: :expired)
  end

  def cancel!
    update!(status: :cancelled)
  end

  def convert_to_invoice!
    return converted_invoice if converted_invoice.present?
    return nil unless status_accepted?

    invoice = user.invoices.create!(
      client: client,
      issue_date: Date.current,
      due_date: Date.current + user.default_payment_terms_days.days,
      line_items: line_items,
      vat_rate: vat_rate,
      notes: notes,
      terms: terms
    )

    update!(converted_invoice: invoice)
    invoice
  end

  def can_accept?
    (status_sent? || status_viewed?) && !expired?
  end

  def can_reject?
    status_sent? || status_viewed?
  end

  def can_expire?
    (status_sent? || status_viewed?) && valid_until < Date.current
  end

  def expired?
    valid_until < Date.current
  end

  def days_until_expiry
    return 0 if expired?

    (valid_until - Date.current).to_i
  end

  def public_url
    return nil if view_token.blank?

    Rails.application.routes.url_helpers.public_quote_url(view_token, host: ENV.fetch("APP_HOST", "localhost:3000"))
  end

  def editable?
    status_draft?
  end

  def sendable?
    status_draft? && line_items.present?
  end

  def convertible?
    status_accepted? && converted_invoice.blank?
  end

  def formatted_total
    ActionController::Base.helpers.number_to_currency(total, unit: "£")
  end

  private

  def set_quote_number
    self.quote_number ||= user.generate_quote_number
  end

  def set_default_dates
    self.issue_date ||= Date.current
    self.valid_until ||= issue_date + 30.days
  end

  def valid_until_after_issue_date
    return unless issue_date && valid_until

    errors.add(:valid_until, "must be after issue date") if valid_until < issue_date
  end
end
