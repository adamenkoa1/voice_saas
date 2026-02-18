# frozen_string_literal: true

class Invoice < ApplicationRecord
  include Numberable
  include Creditable
  include LineItemCalculable

  # Associations
  belongs_to :user
  belongs_to :client
  has_many :payments, dependent: :destroy
  has_one :source_quote, class_name: "Quote", foreign_key: :converted_invoice_id

  # Active Storage
  has_one_attached :pdf
  has_one_attached :audio

  # Enums
  enum :status, {
    draft: 0,
    sent: 1,
    viewed: 2,
    paid: 3,
    overdue: 4,
    cancelled: 5
  }, prefix: true

  # Validations
  validates :invoice_number, presence: true, uniqueness: { scope: :user_id }
  validates :issue_date, presence: true
  validates :due_date, presence: true
  validates :subtotal, :vat_amount, :total, :amount_paid,
            numericality: { greater_than_or_equal_to: 0 }
  validates :line_items, presence: true, on: :update
  validate :due_date_after_issue_date

  # Scopes
  scope :draft, -> { status_draft }
  scope :outstanding, -> { where(status: [ :sent, :viewed, :overdue ]) }
  scope :paid, -> { status_paid }
  scope :overdue_candidates, -> {
    where(status: [ :sent, :viewed ])
      .where("due_date < ?", Date.current)
  }
  scope :needing_reminder, -> {
    where("next_reminder_scheduled_at <= ?", Time.current)
      .where(status: [ :sent, :viewed ])
      .where(chase_enabled: true)
  }
  scope :created_via_voice, -> { where(created_via_voice: true) }
  scope :in_date_range, ->(start_date, end_date) {
    where(issue_date: start_date..end_date)
  }
  scope :ordered, -> { order(issue_date: :desc) }
  scope :recent, -> { order(created_at: :desc).limit(10) }

  # Callbacks
  before_validation :set_invoice_number, on: :create
  before_validation :set_default_dates, on: :create

  # Instance methods
  def mark_as_sent!
    update!(
      status: :sent,
      sent_at: Time.current,
      next_reminder_scheduled_at: due_date + 3.days
    )
  end

  def mark_as_viewed!
    return unless status_sent?

    update!(status: :viewed, viewed_at: Time.current)
    increment!(:view_count)
  end

  def mark_as_paid!(payment_method: nil, reference: nil)
    update!(
      status: :paid,
      paid_at: Time.current,
      payment_method: payment_method,
      payment_reference: reference,
      amount_paid: total
    )
  end

  def mark_as_overdue!
    return unless status_sent? || status_viewed?

    update!(status: :overdue)
  end

  def cancel!
    update!(status: :cancelled)
  end

  def balance_due
    total - amount_paid
  end

  def fully_paid?
    amount_paid >= total
  end

  def partially_paid?
    amount_paid.positive? && amount_paid < total
  end

  def overdue?
    !status_paid? && !status_cancelled? && due_date < Date.current
  end

  def days_overdue
    return 0 unless overdue?

    (Date.current - due_date).to_i
  end

  def days_until_due
    return 0 if due_date <= Date.current

    (due_date - Date.current).to_i
  end

  def public_url
    return nil if view_token.blank?

    Rails.application.routes.url_helpers.public_invoice_url(view_token, host: ENV.fetch("APP_HOST", "localhost:3000"))
  end

  def editable?
    status_draft?
  end

  def sendable?
    status_draft? && line_items.present?
  end

  def record_reminder_sent!
    update!(
      reminder_count: reminder_count + 1,
      last_reminder_sent_at: Time.current,
      next_reminder_scheduled_at: calculate_next_reminder_date
    )
  end

  def formatted_total
    ActionController::Base.helpers.number_to_currency(total, unit: "£")
  end

  private

  def set_invoice_number
    self.invoice_number ||= user.generate_invoice_number
  end

  def set_default_dates
    self.issue_date ||= Date.current
    self.due_date ||= issue_date + user.default_payment_terms_days.days
  end

  def due_date_after_issue_date
    return unless issue_date && due_date

    errors.add(:due_date, "must be on or after issue date") if due_date < issue_date
  end

  def calculate_next_reminder_date
    # Reminder schedule: 3, 7, 14, 21, 30 days after due date
    reminder_schedule = [ 3, 7, 14, 21, 30 ]
    next_days = reminder_schedule[reminder_count] || 30

    due_date + next_days.days
  end
end
