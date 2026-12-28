require "test_helper"

class CurrentUserControllerTest < ActionDispatch::IntegrationTest
  test "should return the authenticated user's details" do
    bob = users(:bob)
    sign_in bob
    get me_url
    assert_response :success
    user = JSON.parse(response.body)["user"]
    assert_equal(
      bob.attributes.slice("id", "name", "email"),
      user.slice("id", "name", "email")
    )
  end
end
