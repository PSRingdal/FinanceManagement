require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  def build_category(**attrs)
    Category.new({ name: "groceries", category_type: "expense" }.merge(attrs))
  end

  test "should be valid with valid attributes" do
    category = build_category
    assert category.valid?
  end

  test "should be valid with income as category type" do
    category = build_category(category_type: "income")
    assert category.valid?
  end

  test "should not be valid without a name" do
    category = build_category(name: "")
    assert_not category.valid?
    assert_includes category.errors[:name], "can't be blank"
  end

  test "should not be valid without a category type" do
    category = build_category(category_type: "")
    assert_not category.valid?
    assert_includes category.errors[:category_type], "can't be blank"
  end

  test "should not be valid with an unrecognised category type" do
    category = build_category(category_type: "investment")
    assert_not category.valid?
    assert_includes category.errors[:category_type], "must be income or expense"
  end
end
