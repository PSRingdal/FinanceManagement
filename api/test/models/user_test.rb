require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(**attrs)
    User.new({ email: "test@example.com", password: "password123" }.merge(attrs))
  end

  test "user is valid with valid attributes" do
    user = build_user
    assert user.valid?
  end

  test "user is valid without a name" do
    user = build_user(name: nil)
    assert user.valid?
  end

  test "user is invalid without an email" do
    user = build_user(email: "")
    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "user is invalid without a password" do
    user = build_user(password: "")
    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "user is invalid with a duplicate email" do
    user = build_user
    assert user.save
    new_user = build_user(email: user.email)

    assert_not new_user.valid?
    assert_includes new_user.errors[:email], "has already been taken"
  end

  test "user can have multiple bank accounts" do
    user = users(:bob)
    assert_equal 2, user.bank_accounts.count
    assert_includes user.bank_accounts, bank_accounts(:bob_account)
    assert_includes user.bank_accounts, bank_accounts(:bob_account_2)
  end
end
