require "test_helper"

class BankAccountTest < ActiveSupport::TestCase
  setup do
    @user = users(:bob)
  end

  def build_account(**attrs)
    BankAccount.new({ bank_name: "HSBC", account_type: "current", currency: "GBP", user: @user }.merge(attrs))
  end

  test "should not save bank account without name" do
    bank_account = build_account(bank_name: "")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:bank_name], "can't be blank"
  end

  test "should save bank account" do
    bank_account = build_account
    assert bank_account.valid?
  end

  test "should not save bank account without account type" do
    bank_account = build_account(account_type: "")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:account_type], "can't be blank"
  end

  test "should not save bank account with an invalid account type" do
    bank_account = build_account(account_type: "Holiday Fund")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:account_type], "is not included in the list"
  end

  test "should save bank account with current account type" do
    bank_account = build_account(account_type: "current")
    assert bank_account.valid?
  end

  test "should save bank account with savings account type" do
    bank_account = build_account(account_type: "savings")
    assert bank_account.valid?
  end

  test "should save bank account with joint account type" do
    bank_account = build_account(account_type: "joint")
    assert bank_account.valid?
  end

  test "should save bank account with an valid currency" do
    bank_account = build_account(currency: "GBP")
    assert bank_account.valid?
  end

  test "should not save bank account with a invalid currency" do
    bank_account = build_account(currency: "ZYX")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:currency], "is not a recognised currency code"
  end

  test "should not save bank account with an invalid currency format" do
    bank_account = build_account(currency: "gbp")
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:currency], "is invalid"
  end

  test "should not save bank account without a user" do
    bank_account = build_account(user: nil)
    assert_not bank_account.valid?
    assert_includes bank_account.errors[:user], "must exist"
  end
end
