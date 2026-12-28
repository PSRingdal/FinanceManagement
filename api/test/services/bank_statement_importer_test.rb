class BankStatementImporterTest < ActionDispatch::IntegrationTest
  setup do
    @bank_account = bank_accounts(:bob_account)
    @bank_statement = bank_statements(:november_statement)
    @invalid_row_statement = bank_statements(:october_statement)
  end

  test "should import all valid transactions from a CSV" do
    @bank_statement.file.attach(valid_csv_file)
    errors = nil
    assert_difference("@bank_account.transactions.count", 2) do
      errors = BankStatementImporter.new(@bank_statement).call
    end
    assert_empty errors
    assert_equal 2, @bank_statement.transactions.count
  end

  test "should import valid transactions and report invalid rows" do
    @invalid_row_statement.file.attach(invalid_row_csv_file)
    errors = nil
    assert_difference("@bank_account.transactions.count", 2) do
      errors = BankStatementImporter.new(@invalid_row_statement).call
    end
    assert_equal 1, errors.count
    assert_equal(4, errors[0][:row_number])
    assert_equal("Invalid date format.", errors[0][:message])
    assert_equal("invalid_date", errors[0][:error_type])
    assert_equal 2, @invalid_row_statement.transactions.count
    assert_equal 1, @invalid_row_statement.import_errors.count
    invalid_row_statement = @invalid_row_statement.import_errors.first
    assert_equal 4, invalid_row_statement.row_number
    assert_equal "Invalid date format.", invalid_row_statement.message
    assert_equal "invalid_date", invalid_row_statement.error_type
  end

  test "should roll back all transactions when an unexpected error occurs" do
    @bank_statement.file.attach(valid_csv_file)
    counter = 0
    transactions = @bank_statement.bank_account.transactions
    original_create = transactions.method(:create)

    assert_no_difference("@bank_account.transactions.count") do
      transactions.stub(:create, ->(*args, **kwargs) {
        counter += 1

        raise "Unexpected error" if counter == 2

        original_create.call(*args, **kwargs)
      }) do
        assert_raises(RuntimeError) do
          BankStatementImporter.new(@bank_statement).call
        end
      end
    end
  end

  test "should not create duplicate transactions when importing the same transaction twice" do
    @bank_statement.file.attach(valid_csv_file)
    errors = nil
    assert_difference("@bank_account.transactions.count", 2) do
      errors = BankStatementImporter.new(@bank_statement).call
    end
    assert_empty errors
    assert_equal 2, @bank_statement.transactions.count

    bank_statement = bank_statements(:january_statement)
    bank_statement.file.attach(valid_csv_file)
    errors = nil
    assert_no_difference("@bank_account.transactions.count") do
      errors = BankStatementImporter.new(bank_statement).call
    end
    assert_empty errors
    assert_equal 0, bank_statement.transactions.count
  end

  def valid_csv_file
    file_fixture_upload("bank_statement.csv", "text/csv")
  end

  def invalid_row_csv_file
    file_fixture_upload("bank_statement_with_invalid_row.csv", "text/csv")
  end
end
