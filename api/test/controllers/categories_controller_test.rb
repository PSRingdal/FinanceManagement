require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  test "should return all categories" do
    get categories_url
    assert_response :ok
    categories = JSON.parse(response.body)["categories"]
    names = categories.map { |category| category["name"] }
    assert_equal(
      [ "groceries", "salary", "subscription" ],
      names.sort!
    )
  end
end
