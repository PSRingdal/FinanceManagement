require "test_helper"

class BankStatementsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @bank_account = bank_accounts(:bob_account)
    @alice_account = bank_accounts(:two)
    @sarah_account = bank_accounts(:sarah_account)
    @bank_statement = bank_statements(:november_statement)
  end

  test "should upload a CSV bank statement" do
    sign_in users(:bob)

    assert_difference("BankStatement.count", 1) do
      assert_enqueued_with(
        job: ProcessBankStatementJob,
        args: ->(job_args) { job_args == [ @bank_account.bank_statements.last.id ] }
      ) do
        upload(csv_file)
      end
    end

    assert_response :created
    assert @bank_account.bank_statements.last.file.attached?
  end

  test "should reject an upload when no file is provided" do
    sign_in users(:bob)

    assert_no_difference("BankStatement.count") do
      upload(nil)
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"], "A file is required"
  end

  test "should reject a CSV file with the wrong content type" do
    sign_in users(:bob)
    wrong_type_file = file_fixture_upload("bank_statement.csv", "application/pdf")

    assert_no_difference("BankStatement.count") do
      upload(wrong_type_file)
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"], "Only CSV files are allowed"
  end

  test "should reject an upload when the file extension is not CSV" do
    sign_in users(:bob)
    txt_file = file_fixture_upload("bank_statement.txt", "text/csv")

    assert_no_difference("BankStatement.count") do
      upload(txt_file)
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"], "Only CSV files are allowed"
  end

  test "should reject an upload when the file exceeds 5 MB" do
    sign_in users(:bob)
    large_file = Rack::Test::UploadedFile.new(
      StringIO.new("a" * (5.megabytes + 1)),
      "text/csv",
      original_filename: "large_bank_statement.csv"
    )

    assert_no_difference("BankStatement.count") do
      upload(large_file)
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"], "File must not exceed 5 MB"
  end

  test "should require the user to be logged in" do
    assert_no_difference("BankStatement.count") do
      upload(csv_file)
    end

    assert_response :unauthorized
  end

  test "should not allow uploading to another user's bank account" do
    sign_in users(:alice)

    assert_no_difference("BankStatement.count") do
      upload(csv_file)
    end

    assert_response :not_found
  end

  test "should return the current user's bank statements" do
    sign_in users(:bob)
    get bank_account_bank_statements_url(@bank_account)
    assert_response :success
    bank_statements = JSON.parse(response.body)["bank_statements"]
    assert_equal([
      bank_statements(:october_statement).id,
      bank_statements(:november_statement).id,
      bank_statements(:december_statement).id,
      bank_statements(:january_statement).id ].sort,
      bank_statements.map { |statement| statement["id"] }.sort
    )
  end

  test "should not return another user's bank statements" do
    sign_in users(:bob)
    get bank_account_bank_statements_url(@alice_account)
    assert_response :not_found
  end

  test "should return an empty array when user has no bank statements" do
    sign_in users(:sarah)
    get bank_account_bank_statements_url(@sarah_account)
    assert_response :success
    assert_equal [], JSON.parse(response.body)["bank_statements"]
  end

  test "should return the requested bank statement and its import errors" do
    import_error = import_errors(:one)

    sign_in users(:bob)
    get bank_account_bank_statement_url(@bank_account, @bank_statement)
    assert_response :success
    bank_statement = JSON.parse(response.body)["bank_statement"]
    import_errors = JSON.parse(response.body)["import_errors"]
    assert_equal(@bank_statement.id, bank_statement["id"])
    assert_equal(
      import_error.attributes.slice("row_number", "message", "error_type"),
      import_errors[0].slice("row_number", "message", "error_type")
    )
  end

  test "should return an empty array when the bank statement has no import errors" do
    sign_in users(:bob)
    @bank_statement = bank_statements(:december_statement)
    get bank_account_bank_statement_url(@bank_account, @bank_statement)
    assert_response :success
    bank_statement = JSON.parse(response.body)["bank_statement"]
    import_errors = JSON.parse(response.body)["import_errors"]
    assert_equal(@bank_statement.id, bank_statement["id"])
    assert_equal([], import_errors)
  end

  test "should not return another user's bank statement" do
    alice_statement = bank_statements(:september_statement)
    sign_in users(:bob)
    get bank_account_bank_statement_url(@alice_account, alice_statement)
    assert_response :not_found
  end

  test "should destroy a bank statement" do
    sign_in users(:bob)
    assert_difference("BankStatement.count", -1) do
      delete bank_account_bank_statement_url(@bank_account, @bank_statement)
    end
    bank_statement_id = JSON.parse(response.body)["id"]
    message = JSON.parse(response.body)["message"]

    assert_equal(@bank_statement.id, bank_statement_id)
    assert_equal("Bank statement successfully deleted", message)
    assert_response :success
  end

  test "should not destroy a bank statement when unauthenticated" do
     assert_no_difference("BankStatement.count") do
      delete bank_account_bank_statement_url(@bank_account, @bank_statement)
    end
    assert_response :unauthorized
  end

  test "should not destroy another user's bank statement" do
    alice_statement = bank_statements(:september_statement)
    sign_in users(:bob)
     assert_no_difference("BankStatement.count") do
      delete bank_account_bank_statement_url(@alice_account, alice_statement)
    end
    assert_response :not_found
  end

  private

  def upload(file)
    post bank_account_bank_statements_url(@bank_account), params: { file: file }
  end

  def csv_file
    file_fixture_upload("bank_statement.csv", "text/csv")
  end
end
