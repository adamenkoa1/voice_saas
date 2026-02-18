# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Clear existing data in development
if Rails.env.development?
  puts "  Clearing existing data..."
  Payment.destroy_all
  UsageRecord.destroy_all
  Quote.destroy_all
  Invoice.destroy_all
  Client.destroy_all
  TeamMember.destroy_all
  User.destroy_all
end

# ============================================
# DEMO USER (Starter tier)
# ============================================
puts "  Creating demo user..."

demo_user = User.new(
  email: "demo@fixflow.app",
  password: "password123",
  business_name: "Smith's Electrical Services",
  contact_name: "John Smith",
  phone: "07700 900123",
  address: "45 High Street\nBirmingham",
  postcode: "B1 1AA",
  trade_type: "Electrician",
  subscription_tier: :starter,
  voice_invoice_credits: 25,
  voice_quote_credits: 8,
  brand_color: "#2563EB",
  invoice_footer: "Thank you for your business!",
  chase_preferences: {
    "enabled" => true,
    "tone" => "friendly",
    "schedule" => [ 3, 7, 14 ]
  },
  invoice_defaults: {
    "payment_terms_days" => 14,
    "vat_rate" => 20.0,
    "bank_details" => {
      "account_name" => "Smith's Electrical Services",
      "sort_code" => "12-34-56",
      "account_number" => "12345678"
    }
  }
)
demo_user.skip_confirmation!
demo_user.save!

puts "  Done: Demo user: demo@fixflow.app / password123"

# ============================================
# CLIENTS
# ============================================
puts "  Creating clients..."

clients_data = [
  { name: "Mrs Jane Brown", email: "jane.brown@email.com", phone: "07700 900456", address: "23 Oak Street\nSolihull", postcode: "B91 3AB", notes: "Prefers morning appointments" },
  { name: "Mr David Wilson", email: "d.wilson@email.com", phone: "07700 900789", address: "8 The Crescent\nEdgbaston", postcode: "B15 2TT", notes: "Has two dogs" },
  { name: "Sarah Thompson", email: "sarah.t@email.com", phone: "07700 900321", address: "156 Kings Road\nMoseley", postcode: "B13 8JY", company_name: "Thompson Designs Ltd" },
  { name: "Robert Clarke", email: "r.clarke@email.com", phone: "07700 900654", address: "42 Church Lane\nHarborne", postcode: "B17 0BH" },
  { name: "Mrs Patricia Green", email: "pat.green@email.com", phone: "07700 900987", address: "7 Victoria Road\nSutton Coldfield", postcode: "B73 5AA", notes: "Key under plant pot" },
  { name: "James Mitchell", email: "j.mitchell@email.com", phone: "07700 900147", address: "99 Station Road\nErdington", postcode: "B23 6UY" },
  { name: "Emma Davies", email: "emma.d@email.com", phone: "07700 900258", address: "31 Park Avenue\nSelly Oak", postcode: "B29 6EJ", company_name: "Davies Property Management" },
  { name: "Michael Turner", email: "m.turner@email.com", phone: "07700 900369", address: "15 Mill Lane\nKings Heath", postcode: "B14 7PQ" },
  { name: "Mrs Linda Harris", email: "linda.h@email.com", phone: "07700 900471", address: "88 Green Lane\nAcocks Green", postcode: "B27 7RD", notes: "Elderly - be patient" },
  { name: "Thomas Anderson", email: "t.anderson@email.com", phone: "07700 900582", address: "64 Manor Road\nStirchley", postcode: "B30 2HP" }
]

clients = clients_data.map do |data|
  demo_user.clients.create!(data)
end

puts "  Done: Created #{clients.count} clients"

# ============================================
# INVOICES (various statuses)
# ============================================
puts "  Creating invoices..."

invoice_templates = [
  {
    client_index: 0,
    status: :paid,
    issue_date: 45.days.ago,
    due_date: 31.days.ago,
    paid_at: 28.days.ago,
    line_items: [
      { "description" => "Full house rewire - labour", "quantity" => 3, "unit_price" => 350.0 },
      { "description" => "Materials (cable, sockets, consumer unit)", "quantity" => 1, "unit_price" => 485.0 }
    ]
  },
  {
    client_index: 1,
    status: :paid,
    issue_date: 30.days.ago,
    due_date: 16.days.ago,
    paid_at: 14.days.ago,
    line_items: [
      { "description" => "Install new consumer unit", "quantity" => 1, "unit_price" => 280.0 },
      { "description" => "RCBO units x6", "quantity" => 6, "unit_price" => 25.0 }
    ]
  },
  {
    client_index: 2,
    status: :paid,
    issue_date: 25.days.ago,
    due_date: 11.days.ago,
    paid_at: 10.days.ago,
    line_items: [
      { "description" => "Emergency callout - tripped consumer unit", "quantity" => 1, "unit_price" => 95.0 }
    ]
  },
  {
    client_index: 3,
    status: :overdue,
    issue_date: 20.days.ago,
    due_date: 6.days.ago,
    line_items: [
      { "description" => "Kitchen rewire", "quantity" => 1, "unit_price" => 450.0 },
      { "description" => "Under cabinet lighting installation", "quantity" => 1, "unit_price" => 180.0 },
      { "description" => "Materials", "quantity" => 1, "unit_price" => 95.0 }
    ],
    reminder_count: 1,
    last_reminder_sent_at: 3.days.ago
  },
  {
    client_index: 4,
    status: :sent,
    issue_date: 10.days.ago,
    due_date: 4.days.from_now,
    sent_at: 10.days.ago,
    line_items: [
      { "description" => "Garden lighting installation", "quantity" => 1, "unit_price" => 320.0 },
      { "description" => "IP65 LED lights x8", "quantity" => 8, "unit_price" => 35.0 },
      { "description" => "Armoured cable 25m", "quantity" => 1, "unit_price" => 85.0 }
    ]
  },
  {
    client_index: 5,
    status: :viewed,
    issue_date: 7.days.ago,
    due_date: 7.days.from_now,
    sent_at: 7.days.ago,
    viewed_at: 5.days.ago,
    view_count: 3,
    line_items: [
      { "description" => "Bathroom extractor fan installation", "quantity" => 1, "unit_price" => 120.0 },
      { "description" => "Timer switch", "quantity" => 1, "unit_price" => 45.0 }
    ]
  },
  {
    client_index: 6,
    status: :sent,
    issue_date: 5.days.ago,
    due_date: 9.days.from_now,
    sent_at: 5.days.ago,
    line_items: [
      { "description" => "Office fit-out - 12 double sockets", "quantity" => 12, "unit_price" => 65.0 },
      { "description" => "Data points x6", "quantity" => 6, "unit_price" => 45.0 },
      { "description" => "Materials", "quantity" => 1, "unit_price" => 180.0 }
    ]
  },
  {
    client_index: 7,
    status: :draft,
    issue_date: 2.days.ago,
    due_date: 12.days.from_now,
    line_items: [
      { "description" => "Smoke alarm installation x4", "quantity" => 4, "unit_price" => 55.0 },
      { "description" => "Heat detector (kitchen)", "quantity" => 1, "unit_price" => 65.0 }
    ],
    created_via_voice: true,
    transcript: "Invoice for Michael Turner, 15 Mill Lane. Four smoke alarms at fifty-five each and one heat detector for the kitchen at sixty-five pounds."
  },
  {
    client_index: 0,
    status: :draft,
    issue_date: 1.day.ago,
    due_date: 13.days.from_now,
    line_items: [
      { "description" => "Additional socket in bedroom", "quantity" => 1, "unit_price" => 85.0 }
    ]
  },
  {
    client_index: 8,
    status: :paid,
    issue_date: 60.days.ago,
    due_date: 46.days.ago,
    paid_at: 50.days.ago,
    line_items: [
      { "description" => "EICR inspection", "quantity" => 1, "unit_price" => 150.0 }
    ]
  }
]

invoices = invoice_templates.map do |template|
  invoice = demo_user.invoices.create!(
    client: clients[template[:client_index]],
    issue_date: template[:issue_date].to_date,
    due_date: template[:due_date].to_date,
    line_items: template[:line_items],
    created_via_voice: template[:created_via_voice] || false,
    transcript: template[:transcript]
  )

  # Update status and related fields
  case template[:status]
  when :sent
    invoice.update!(
      status: :sent,
      sent_at: template[:sent_at]
    )
  when :viewed
    invoice.update!(
      status: :viewed,
      sent_at: template[:sent_at],
      viewed_at: template[:viewed_at],
      view_count: template[:view_count] || 1
    )
  when :paid
    invoice.update!(
      status: :paid,
      sent_at: template[:issue_date] + 1.day,
      paid_at: template[:paid_at],
      amount_paid: invoice.total,
      payment_method: %w[bank_transfer card cash].sample
    )
  when :overdue
    invoice.update!(
      status: :overdue,
      sent_at: template[:issue_date] + 1.day,
      reminder_count: template[:reminder_count] || 0,
      last_reminder_sent_at: template[:last_reminder_sent_at]
    )
  end

  invoice
end

puts "  Done: Created #{invoices.count} invoices"

# ============================================
# QUOTES
# ============================================
puts "  Creating quotes..."

quote_templates = [
  {
    client_index: 9,
    status: :sent,
    issue_date: 5.days.ago,
    valid_until: 25.days.from_now,
    description: "Full bathroom electrical installation including underfloor heating",
    line_items: [
      { "description" => "Bathroom rewire", "quantity" => 1, "unit_price" => 380.0 },
      { "description" => "Underfloor heating mat + thermostat", "quantity" => 1, "unit_price" => 450.0 },
      { "description" => "Heated towel rail connection", "quantity" => 1, "unit_price" => 85.0 },
      { "description" => "Shaver socket", "quantity" => 1, "unit_price" => 75.0 }
    ]
  },
  {
    client_index: 3,
    status: :accepted,
    issue_date: 15.days.ago,
    valid_until: 15.days.from_now,
    accepted_at: 12.days.ago,
    description: "Home office setup with dedicated circuit",
    line_items: [
      { "description" => "Dedicated 32A circuit for office", "quantity" => 1, "unit_price" => 220.0 },
      { "description" => "Double sockets x4", "quantity" => 4, "unit_price" => 65.0 },
      { "description" => "USB charging sockets x2", "quantity" => 2, "unit_price" => 45.0 }
    ]
  },
  {
    client_index: 6,
    status: :viewed,
    issue_date: 3.days.ago,
    valid_until: 27.days.from_now,
    viewed_at: 2.days.ago,
    view_count: 2,
    description: "Car charger installation (7kW)",
    line_items: [
      { "description" => "7kW EV charger supply and install", "quantity" => 1, "unit_price" => 850.0 },
      { "description" => "Consumer unit upgrade for dedicated circuit", "quantity" => 1, "unit_price" => 180.0 }
    ]
  },
  {
    client_index: 1,
    status: :rejected,
    issue_date: 20.days.ago,
    valid_until: 10.days.from_now,
    rejected_at: 18.days.ago,
    rejection_reason: "Found a cheaper quote",
    description: "Loft conversion electrics",
    line_items: [
      { "description" => "Loft conversion full electrical", "quantity" => 1, "unit_price" => 1200.0 }
    ]
  },
  {
    client_index: 8,
    status: :draft,
    issue_date: Date.current,
    valid_until: 30.days.from_now,
    description: "New build garage electrical installation",
    line_items: [
      { "description" => "Garage electrical first fix", "quantity" => 1, "unit_price" => 350.0 },
      { "description" => "Garage electrical second fix", "quantity" => 1, "unit_price" => 280.0 },
      { "description" => "LED strip lighting", "quantity" => 1, "unit_price" => 120.0 }
    ],
    created_via_voice: true,
    transcript: "Quote for Linda Harris at 88 Green Lane. New garage electrics - first fix three fifty, second fix two eighty, and LED strip lighting one twenty."
  }
]

quotes = quote_templates.map do |template|
  quote = demo_user.quotes.create!(
    client: clients[template[:client_index]],
    issue_date: template[:issue_date].to_date,
    valid_until: template[:valid_until].to_date,
    description: template[:description],
    line_items: template[:line_items],
    created_via_voice: template[:created_via_voice] || false,
    transcript: template[:transcript]
  )

  case template[:status]
  when :sent
    quote.update!(status: :sent, sent_at: template[:issue_date] + 1.day)
  when :viewed
    quote.update!(
      status: :viewed,
      sent_at: template[:issue_date] + 1.day,
      viewed_at: template[:viewed_at],
      view_count: template[:view_count] || 1
    )
  when :accepted
    quote.update!(
      status: :accepted,
      sent_at: template[:issue_date] + 1.day,
      accepted_at: template[:accepted_at]
    )
  when :rejected
    quote.update!(
      status: :rejected,
      sent_at: template[:issue_date] + 1.day,
      rejected_at: template[:rejected_at],
      rejection_reason: template[:rejection_reason]
    )
  end

  quote
end

puts "  Done: Created #{quotes.count} quotes"

# ============================================
# SUMMARY
# ============================================
puts ""
puts "=" * 50
puts "Seeding complete!"
puts "=" * 50
puts ""
puts "Demo account:"
puts "  Email:    demo@fixflow.app"
puts "  Password: password123"
puts ""
puts "Data created:"
puts "  - #{Client.count} clients"
puts "  - #{Invoice.count} invoices (#{Invoice.status_paid.count} paid, #{Invoice.status_overdue.count} overdue, #{Invoice.status_draft.count} draft)"
puts "  - #{Quote.count} quotes (#{Quote.status_accepted.count} accepted, #{Quote.status_draft.count} draft)"
puts ""
puts "Outstanding amount: GBP #{format("%.2f", demo_user.outstanding_amount)}"
puts ""
