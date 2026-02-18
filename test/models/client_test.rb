# frozen_string_literal: true

require "test_helper"

class ClientTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email: "test@fixflow.app",
      password: "password123",
      business_name: "Test Business",
      contact_name: "John"
    )
    @user.skip_confirmation!
    @user.save!
  end

  test "valid client" do
    client = @user.clients.build(name: "Test Client")
    assert client.valid?
  end

  test "requires name" do
    client = @user.clients.build(name: nil)
    assert_not client.valid?
  end

  test "validates email format" do
    client = @user.clients.build(name: "Test", email: "valid@email.com")
    assert client.valid?

    client.email = "invalid"
    assert_not client.valid?
  end

  test "validates UK postcode format" do
    client = @user.clients.build(name: "Test", postcode: "SW1A 1AA")
    assert client.valid?

    client.postcode = "INVALID"
    assert_not client.valid?
  end

  test "normalizes name on save" do
    client = @user.clients.create!(name: "Mrs. Jane Brown")
    assert_equal "mrs jane brown", client.name_normalized
  end

  test "normalizes UK phone on save" do
    client = @user.clients.create!(name: "Test", phone: "07700900123")
    assert_equal "+447700900123", client.phone_normalized
  end

  test "archive and unarchive" do
    client = @user.clients.create!(name: "Test")

    assert_nil client.archived_at
    assert_not client.archived?

    client.archive!
    assert_not_nil client.archived_at
    assert client.archived?

    client.unarchive!
    assert_nil client.archived_at
  end

  test "active scope excludes archived" do
    active_client = @user.clients.create!(name: "Active")
    archived_client = @user.clients.create!(name: "Archived")
    archived_client.archive!

    assert_includes @user.clients.active, active_client
    assert_not_includes @user.clients.active, archived_client
  end

  test "search scope finds by name" do
    client = @user.clients.create!(name: "Jane Smith")
    @user.clients.create!(name: "John Doe")

    results = @user.clients.search("jane")
    assert_includes results, client
    assert_equal 1, results.count
  end
end
