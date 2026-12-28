require "test_helper"

class UserSessionsTest < ActionDispatch::IntegrationTest
  test "should log in a user with valid credentials" do
    params = {
      user: {
        email: users(:bob).email,
        password: "password123"
      }
    }
    post user_session_url, params: params
    assert_response :success
    user = JSON.parse(response.body)["user"]
    assert_equal(users(:bob).email, user["email"])
    assert user["id"].present?
    assert_equal "application/json", response.media_type
  end

  test "should not log in a user with invalid credentials" do
    params = {
      user: {
        email: "email@invalid.com",
        password: "password123"
      }
    }
    post user_session_url, params: params
    assert_response :unauthorized
  end

  test "should not log in a user with an incorrect password" do
    params = {
      user: {
        email: users(:bob).email,
        password: "password1234"
      }
    }
    post user_session_url, params: params
    assert_response :unauthorized
  end

  test "should log out an authenticated user" do
    sign_in users(:bob)
    delete destroy_user_session_url
    assert_response :no_content
  end
end
