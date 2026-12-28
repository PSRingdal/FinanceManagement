require "test_helper"

class TransactionsControllerTest < ActionDispatch::IntegrationTest
   setup do
    @bank_account = bank_accounts(:bob_account)
    @transaction = transactions(:grocery_payment)
  end

  test "should return transactions for the authenticated user's bank account" do
    sign_in users(:bob)
    get bank_account_transactions_url(@bank_account)
    assert_response :ok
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

  test "should update a transaction belonging to the authenticated user's bank account" do
    sign_in users(:bob)
    params = {
      transaction: {
        description: "Updated grocery payment",
        amount: -250,
        category_id: categories(:subscription).id
      }
    }
    patch bank_account_transaction_url(@bank_account, @transaction), params: params
    assert_response :ok
    updated_transaction = JSON.parse(response.body)["transaction"]

    expected = @transaction.reload.as_json(
      only: [ :id, :date, :description, :amount, :category_id, :created_at, :updated_at ]
    )
    assert_equal expected, updated_transaction
    assert @transaction.is_manually_edited?
  end

  test "should not update a transaction with an invalid amount" do
    sign_in users(:bob)
    original_attributes = @transaction.slice(:description, :amount, :category_id)
    params = {
      transaction: {
        description: "Updated grocery payment",
        amount: 0,
        category_id: categories(:subscription).id
      }
    }
    patch bank_account_transaction_url(@bank_account, @transaction), params: params
    assert_response :unprocessable_entity
    assert_equal original_attributes, @transaction.reload.slice(:description, :amount, :category_id)
    assert_not @transaction.is_manually_edited?
  end
end
