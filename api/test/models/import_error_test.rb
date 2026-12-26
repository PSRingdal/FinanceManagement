require "test_helper"

class ImportErrorTest < ActiveSupport::TestCase
  setup do
    @bank_statement = bank_statements(:november_statement)
  end

  def build_error(**attrs)
    ImportError.new({ row_number: 1, error_type: "invalid_date", message: "Invalid date format", bank_statement: @bank_statement }.merge(attrs))
  end

  test "should be valid with valid attributes" do
    import_error = build_error
    assert import_error.valid?
  end

  test "should belong to a bank statement" do
    import_error = build_error
    assert_equal @bank_statement, import_error.bank_statement
  end

  test "should be invalid without a row number" do
    import_error = build_error(row_number: nil)
    assert_not import_error.valid?
    assert_includes import_error.errors[:row_number], "can't be blank"
  end

  test "should be invalid with a row number of zero" do
    import_error = build_error(row_number: 0)
    assert_not import_error.valid?
    assert_includes import_error.errors[:row_number], "must be greater than 0"
  end

  test "should be invalid with a negative row number" do
    import_error = build_error(row_number: -1)
    assert_not import_error.valid?
    assert_includes import_error.errors[:row_number], "must be greater than 0"
  end

  test "should be invalid with a decimal row number" do
    import_error = build_error(row_number: 1.5)
    assert_not import_error.valid?
    assert_includes import_error.errors[:row_number], "must be an integer"
  end

  test "should be invalid without an error type" do
    import_error = build_error(error_type: "")
    assert_not import_error.valid?
    assert_includes import_error.errors[:error_type], "can't be blank"
  end

  test "should be invalid without a message" do
    import_error = build_error(message: "")
    assert_not import_error.valid?
    assert_includes import_error.errors[:message], "can't be blank"
  end
end
