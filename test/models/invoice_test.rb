# frozen_string_literal: true

require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email: "test@fixflow.app",
      password: "password123",
      business_name: "Test Business",
      contact_name: "John"
    )
    @user.skip_confirmation!
    @user.save!

    @client = @user.clients.create!(
      name: "Test Client",
      email: "client@test.com"
    )
  end

  test "valid invoice with line items" do
    invoice = @user.invoices.build(
      client: @client,
      line_items: [
        { "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }
      ]
    )
    assert invoice.valid?
  end

  test "auto-generates invoice number" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )
    assert_match(/^INV-\d{4}-\d{3}$/, invoice.invoice_number)
  end

  test "auto-generates view token" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )
    assert_not_nil invoice.view_token
  end

  test "calculates VAT correctly" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [
        { "description" => "Labour", "quantity" => 2, "unit_price" => 50.0 },
        { "description" => "Materials", "quantity" => 1, "unit_price" => 25.0 }
      ]
    )

    assert_equal 125.0, invoice.subtotal
    assert_equal 25.0, invoice.vat_amount
    assert_equal 150.0, invoice.total
  end

  test "default status is draft" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )
    assert_equal "draft", invoice.status
  end

  test "mark_as_sent changes status and sets sent_at" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )
    invoice.mark_as_sent!

    assert_equal "sent", invoice.status
    assert_not_nil invoice.sent_at
  end

  test "editable only when draft" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )

    assert invoice.editable?
    invoice.mark_as_sent!
    assert_not invoice.editable?
  end

  test "overdue detection" do
    invoice = @user.invoices.create!(
      client: @client,
      issue_date: 30.days.ago,
      due_date: 10.days.ago,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )
    invoice.update!(status: :sent)

    assert invoice.overdue?
    assert_equal 10, invoice.days_overdue
  end

  test "balance_due calculation" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )

    assert_equal 120.0, invoice.balance_due

    invoice.update!(amount_paid: 50.0)
    assert_equal 70.0, invoice.balance_due
  end

  test "fully_paid returns true when amount_paid equals total" do
    invoice = @user.invoices.create!(
      client: @client,
      line_items: [{ "description" => "Work", "quantity" => 1, "unit_price" => 100.0 }]
    )

    assert_not invoice.fully_paid?
    invoice.update!(amount_paid: 120.0)
    assert invoice.fully_paid?
  end
end
