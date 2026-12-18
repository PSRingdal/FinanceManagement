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

  private

  def create_bank_account(overrides = {})
    post bank_accounts_url, params: { bank_account: valid_params.merge(overrides) }
  end

  def valid_params
    { bank_name: "Barclays", account_type: "current", currency: "GBP", name: "Main account" }
  end
end
