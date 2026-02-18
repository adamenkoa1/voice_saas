# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email: "test@fixflow.app",
      password: "password123",
      business_name: "Smith Electrical Ltd",
      contact_name: "John Smith"
    )
    @user.skip_confirmation!
  end

  test "valid user" do
    assert @user.valid?
  end

  test "requires email" do
    @user.email = nil
    assert_not @user.valid?
  end

  test "requires business_name" do
    @user.business_name = nil
    assert_not @user.valid?
  end

  test "requires contact_name" do
    @user.contact_name = nil
    assert_not @user.valid?
  end

  test "validates UK postcode format" do
    @user.postcode = "SW1A 1AA"
    assert @user.valid?

    @user.postcode = "B1 1AA"
    assert @user.valid?

    @user.postcode = "INVALID"
    assert_not @user.valid?
  end

  test "validates VAT number format" do
    @user.vat_number = "GB123456789"
    assert @user.valid?

    @user.vat_number = "INVALID"
    assert_not @user.valid?
  end

  test "default subscription tier is free" do
    @user.save!
    assert_equal "free", @user.subscription_tier
  end

  test "default credits for free tier" do
    @user.save!
    assert_equal 3, @user.voice_invoice_credits
    assert_equal 3, @user.voice_quote_credits
  end

  test "can_create_voice_invoice returns true with credits" do
    @user.save!
    assert @user.can_create_voice_invoice?
  end

  test "can_create_voice_invoice returns false without credits" do
    @user.save!
    @user.update!(voice_invoice_credits: 0)
    assert_not @user.can_create_voice_invoice?
  end

  test "unlimited_credits for pro tier" do
    @user.save!
    @user.update!(subscription_tier: :pro)
    assert @user.unlimited_credits?
  end

  test "generates sequential invoice numbers" do
    @user.save!
    assert_equal "INV-2026-001", @user.generate_invoice_number
    assert_equal "INV-2026-002", @user.generate_invoice_number
  end

  test "generates sequential quote numbers" do
    @user.save!
    assert_equal "Q-2026-001", @user.generate_quote_number
    assert_equal "Q-2026-002", @user.generate_quote_number
  end

  test "deduct_invoice_credit decrements credits" do
    @user.save!
    initial = @user.voice_invoice_credits
    @user.deduct_invoice_credit!
    assert_equal initial - 1, @user.reload.voice_invoice_credits
  end

  test "deduct_invoice_credit does nothing for pro tier" do
    @user.save!
    @user.update!(subscription_tier: :pro, voice_invoice_credits: 60)
    @user.deduct_invoice_credit!
    assert_equal 60, @user.reload.voice_invoice_credits
  end
end
