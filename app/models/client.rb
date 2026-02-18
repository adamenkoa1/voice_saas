# frozen_string_literal: true

class Client < ApplicationRecord
  include FuzzyMatchable

  # Associations
  belongs_to :user
  has_many :invoices, dependent: :restrict_with_error
  has_many :quotes, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :email,
            format: { with: URI::MailTo::EMAIL_REGEXP },
            allow_blank: true
  validates :phone, length: { maximum: 20 }, allow_blank: true
  validates :postcode,
            format: {
              with: /\A[A-Z]{1,2}\d[A-Z\d]? ?\d[A-Z]{2}\z/i,
              message: "must be a valid UK postcode"
            },
            allow_blank: true

  # Scopes
  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }
  scope :with_outstanding_invoices, -> {
    joins(:invoices)
      .where(invoices: { status: [ :sent, :viewed, :overdue ] })
      .distinct
  }
  scope :search, ->(query) {
    where(
      "name ILIKE :q OR email ILIKE :q OR phone ILIKE :q",
      q: "%#{sanitize_sql_like(query)}%"
    )
  }
  scope :ordered, -> { order(:name) }

  # Instance methods
  def archive!
    update!(archived_at: Time.current)
  end

  def unarchive!
    update!(archived_at: nil)
  end

  def archived?
    archived_at.present?
  end

  def total_invoiced
    invoices.sum(:total)
  end

  def total_outstanding
    invoices.outstanding.sum(:total)
  end

  def total_paid
    invoices.paid.sum(:total)
  end

  def invoice_count
    invoices.count
  end

  def quote_count
    quotes.count
  end

  def accepted_quotes_count
    quotes.accepted.count
  end

  def quote_acceptance_rate
    return 0 if quote_count.zero?

    (accepted_quotes_count.to_f / quotes.where(status: [ :accepted, :rejected ]).count * 100).round(1)
  end

  def update_stats!
    update!(
      total_invoiced: invoices.sum(:total),
      total_paid: invoices.paid.sum(:total),
      avg_payment_days: calculate_avg_payment_days
    )
  end

  def full_address
    [ address, postcode ].compact_blank.join(", ")
  end

  def display_name
    company_name.presence || name
  end

  private

  def calculate_avg_payment_days
    paid_invoices = invoices.paid.where.not(paid_at: nil)
    return nil if paid_invoices.empty?

    total_days = paid_invoices.sum do |invoice|
      (invoice.paid_at.to_date - invoice.issue_date).to_i
    end

    total_days / paid_invoices.count
  end
end
