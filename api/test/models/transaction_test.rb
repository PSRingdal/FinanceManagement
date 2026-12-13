require "test_helper"

class TransactionTest < ActiveSupport::TestCase
  setup do
    @bank_account = bank_accounts(:bob_account)
    @date = Date.new(2026, 10, 12)
  end

  def build_transaction(**attrs)
    Transaction.new({ date: @date, description: "Tesco groceries", amount: 35.00, bank_account: @bank_account }.merge(attrs))
  end

  test "should be valid with valid attributes" do
    transaction = build_transaction
    assert transaction.valid?
  end

  test "should not be valid without a date" do
    transaction = build_transaction(date: nil)
    assert_not transaction.valid?
    assert_includes transaction.errors[:date], "can't be blank"
  end

  test "should not be valid without a description" do
    transaction = build_transaction(description: "")
    assert_not transaction.valid?
    assert_includes transaction.errors[:description], "can't be blank"
  end

  test "should not be valid without an amount" do
    transaction = build_transaction(amount: nil)
    assert_not transaction.valid?
    assert_includes transaction.errors[:amount], "can't be blank"
  end

  test "should not be valid with a zero amount" do
    transaction = build_transaction(amount: 0)
    assert_not transaction.valid?
    assert_includes transaction.errors[:amount], "can't be zero"
  end

  test "should not be valid without a bank account" do
    transaction = build_transaction(bank_account: nil)
    assert_not transaction.valid?
    assert_includes transaction.errors[:bank_account], "must exist"
  end

  test "should be valid with a negative amount" do
    transaction = build_transaction(amount: -25.00)
    assert transaction.valid?
  end

  test "should not be valid with a whitespace-only description" do
    transaction = build_transaction(description: "  ")
    assert_not transaction.valid?
    assert_includes transaction.errors[:description], "can't be blank"
  end

  test "should be valid without a bank statement" do
    transaction = build_transaction(bank_statement: nil)
    assert transaction.valid?
  end

  test "should be valid without a category" do
    transaction = build_transaction(category: nil)
    assert transaction.valid?
  end
end
