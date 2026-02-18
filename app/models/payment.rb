# frozen_string_literal: true

class Payment < ApplicationRecord
  # Associations
  belongs_to :invoice
  belongs_to :user

  # Enums
  enum :payment_method, {
    bank_transfer: 0,
    cash: 1,
    card: 2,
    cheque: 3,
    other: 4
  }, prefix: true

  # Validations
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :payment_method, presence: true
  validates :payment_date, presence: true
  validate :amount_not_exceeding_balance

  # Callbacks
  after_save :update_invoice_amount_paid
  after_destroy :update_invoice_amount_paid

  # Scopes
  scope :in_date_range, ->(start_date, end_date) {
    where(payment_date: start_date..end_date)
  }
  scope :this_month, -> {
    where(payment_date: Date.current.beginning_of_month..Date.current.end_of_month)
  }
  scope :this_year, -> {
    where(payment_date: Date.current.beginning_of_year..Date.current.end_of_year)
  }
  scope :ordered, -> { order(payment_date: :desc) }

  # Instance methods
  def formatted_amount
    ActionController::Base.helpers.number_to_currency(amount, unit: "£")
  end

  def payment_method_label
    payment_method.to_s.titleize
  end

  private

  def amount_not_exceeding_balance
    return unless invoice && amount

    other_payments = invoice.payments.where.not(id: id).sum(:amount)
    max_payment = invoice.total - other_payments

    if amount > max_payment
      errors.add(:amount, "exceeds remaining balance of £#{"%.2f" % max_payment}")
    end
  end

  def update_invoice_amount_paid
    new_amount_paid = invoice.payments.sum(:amount)
    invoice.update!(amount_paid: new_amount_paid)

    # Mark invoice as paid if fully paid
    invoice.mark_as_paid! if invoice.fully_paid? && !invoice.status_paid?
  end
end
