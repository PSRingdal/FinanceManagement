require "test_helper"

class UserRegistrationTest < ActionDispatch::IntegrationTest
  test "should register a user with valid attributes" do
    assert_difference("User.count", 1) do
      post user_registration_url, params: { user: { email: "test@example.com", password: "password123" } }
    end
    assert_response :created
    user = JSON.parse(response.body)["user"]
    assert_equal("test@example.com", user["email"])
    assert user["id"].present?
    assert_equal "application/json", response.media_type
  end

  test "should not register a user without an email" do
    assert_no_difference("User.count") do
      post user_registration_url, params: { user: { email: "", password: "password123" } }
    end
    assert_response :unprocessable_entity
    errors = JSON.parse(response.body)["errors"]
    assert_equal([ "Email can't be blank" ], errors)
    assert_equal "application/json", response.media_type
  end

  test "should not register a user without a password" do
    assert_no_difference("User.count") do
      post user_registration_url, params: { user: { email: "test@example.com", password: "" } }
    end
    assert_response :unprocessable_entity
    errors = JSON.parse(response.body)["errors"]
    assert_equal([ "Password can't be blank" ], errors)
    assert_equal "application/json", response.media_type
  end
end
