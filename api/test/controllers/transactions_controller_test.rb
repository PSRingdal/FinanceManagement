require "test_helper"

class TransactionsControllerTest < ActionDispatch::IntegrationTest
   setup do
    @bank_account = bank_accounts(:bob_account)
  end

  test "should return transactions for the authenticated user's bank account" do
    sign_in users(:bob)
    get bank_account_transactions_url(@bank_account)
    assert_response :success
    transactions = JSON.parse(response.body)["transactions"]
    expected = @bank_account.transactions.as_json(
      only: [ :id, :date, :description, :amount, :category_id, :created_at ]
    )
    assert_equal(expected, transactions)
  end

  test "should not return transactions when user is unauthenticated" do
    get bank_account_transactions_url(@bank_account)
    assert_response :unauthorized
    assert_equal(
      "You need to sign in or sign up before continuing.",
      response.body
    )
  end

  test "should not return transactions belonging to another user" do
    @alice_account = bank_accounts(:two)
    sign_in users(:bob)
    get bank_account_transactions_url(@alice_account)
    assert_response :not_found
  end
end
