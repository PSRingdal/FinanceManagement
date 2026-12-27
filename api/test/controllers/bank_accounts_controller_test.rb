require "test_helper"

class BankAccountsControllerTest < ActionDispatch::IntegrationTest
  test "should create a bank account" do
    sign_in users(:bob)

    assert_difference("BankAccount.count", 1) do
      create_bank_account
    end

    assert_response :created
    assert_equal users(:bob), BankAccount.last.user
  end

  test "should reject a bank account without a bank name" do
    sign_in users(:bob)

    assert_no_difference("BankAccount.count") do
      create_bank_account(bank_name: "")
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"]["bank_name"], "can't be blank"
  end

  test "should require the user to be logged in" do
    assert_no_difference("BankAccount.count") do
      create_bank_account
    end

    assert_response :unauthorized
  end

  test "should assign bank account to the authenticated user" do
    sign_in users(:bob)

    assert_difference("BankAccount.count", 1) do
      create_bank_account(user_id: users(:alice).id)
    end

    assert_response :created
    assert_equal users(:bob).id, BankAccount.last.user_id
  end

  test "should return only the current user's bank accounts" do
    sign_in users(:bob)
    get bank_accounts_url

    assert_response :success
    bank_accounts = JSON.parse(response.body)["bank_accounts"]
    assert_equal([ bank_accounts(:bob_account).id, bank_accounts(:bob_account_2).id ].sort,
      bank_accounts.map { |account| account["id"] }.sort
    )
  end

  test "should return an empty array when the current user has no bank accounts" do
    sign_in users(:john)
    get bank_accounts_url
    assert_response :success
    assert_equal [], JSON.parse(response.body)["bank_accounts"]
  end

  test "should return unauthorized when the user is not authenticated" do
    get bank_accounts_url
    assert_response :unauthorized
  end

  private

  def create_bank_account(overrides = {})
    post bank_accounts_url, params: { bank_account: valid_params.merge(overrides) }
  end

  def valid_params
    { bank_name: "Barclays", account_type: "current", currency: "GBP", name: "Main account" }
  end
end
