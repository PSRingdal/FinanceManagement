require "test_helper"

class BankAccountTest < ActiveSupport::TestCase
  setup do
    @user = users(:bob)
  end

  def build_account(**attrs)
    BankAccount.new({ bank_name: "HSBC", account_type: "current", currency: "GBP", user: @user }.merge(attrs))
  end

  test "should be valid with valid attributes" do
    bank_account = build_account
    assert bank_account.valid?
  end

  test "should not be valid without a bank name" do
    bank_account = build_account(bank_name: "")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:bank_name], "can't be blank"
  end

  test "should not be valid without an account type" do
    bank_account = build_account(account_type: "")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:account_type], "can't be blank"
  end

  test "should not be valid with an invalid account type" do
    bank_account = build_account(account_type: "Holiday Fund")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:account_type], "is not included in the list"
  end

  test "should be valid with a savings account type" do
    bank_account = build_account(account_type: "savings")
    assert bank_account.valid?
  end

  test "should be valid with a joint account type" do
    bank_account = build_account(account_type: "joint")
    assert bank_account.valid?
  end

  test "should not be valid without a currency" do
    bank_account = build_account(currency: "")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:currency], "can't be blank"
  end

  test "should not be valid with an unrecognised currency" do
    bank_account = build_account(currency: "ZYX")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:currency], "is not a recognised currency code"
  end


  test "should not be valid with a lowercase currency" do
    bank_account = build_account(currency: "gbp")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:currency], "is invalid"
  end

  test "should not be valid without a user" do
    bank_account = build_account(user: nil)
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:user], "must exist"
  end
end
