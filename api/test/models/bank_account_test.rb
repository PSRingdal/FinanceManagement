require "test_helper"

class BankAccountTest < ActiveSupport::TestCase
 test "should not save bank account without name" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "", account_type: "current", currency: "GBP",  user_id: bob.id)
  assert_not bank_account.save
 end

 test "should save bank account" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "current", currency: "GBP", user_id: bob.id )
  assert bank_account.save
 end

 test "should not save bank account without account type" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "", currency: "GBP", user_id: bob.id )
  assert_not bank_account.save
 end

 test "should not save bank account with an invalid account type" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "Holiday Fund", currency: "GBP", user_id: bob.id )
  assert_not bank_account.save
 end

 test "should save bank account with current account type" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "current", currency: "GBP", user_id: bob.id )
  assert bank_account.save
 end

 test "should save bank account with savings account type" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "savings", currency: "GBP", user_id: bob.id )
  assert bank_account.save
 end

 test "should save bank account with joint account type" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "joint", currency: "GBP", user_id: bob.id )
  assert bank_account.save
 end

 test "should save bank account with an valid currency" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "current", currency: "GBP", user_id: bob.id )
  assert bank_account.save
 end

 test "should not save bank account with a invalid currency" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "current", currency: "ZYX", user_id: bob.id )
  assert_not bank_account.save
 end

 test "should not save bank account with an invalid currency format" do
  bob = users(:bob)
  bank_account = BankAccount.new(bank_name: "HSBC", account_type: "current", currency: "gbp", user_id: bob.id )
  assert_not bank_account.save
 end

end
