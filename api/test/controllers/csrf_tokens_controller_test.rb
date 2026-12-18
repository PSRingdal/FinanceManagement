require "test_helper"

class CsrfTokensControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get csrf_token_url
    assert_response :success
  end
end
