require "test_helper"

class BankStatementsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @bank_account = bank_accounts(:bob_account)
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

  private

  def upload(file)
    post bank_account_bank_statements_url(@bank_account), params: { file: file }
  end

  def csv_file
    file_fixture_upload("bank_statement.csv", "text/csv")
  end
end
