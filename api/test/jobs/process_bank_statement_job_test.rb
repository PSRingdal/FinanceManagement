require "test_helper"

class ProcessBankStatementJobTest < ActiveJob::TestCase
  setup do
    @bank_statement = bank_statements(:november_statement)
    @invalid_row_statement = bank_statements(:october_statement)
  end

  test "should mark bank statement as completed after successful processing" do
    @bank_statement.file.attach(valid_csv_file)
    assert_difference("@bank_statement.transactions.count", 2) do
      ProcessBankStatementJob.perform_now(@bank_statement.id)
    end
    @bank_statement.reload
    assert_equal "completed", @bank_statement.status
  end

  test "should mark bank statement as completed when CSV contains invalid rows" do
    @invalid_row_statement.file.attach(invalid_row_csv_file)
    ProcessBankStatementJob.perform_now(@invalid_row_statement.id)
    @invalid_row_statement.reload
    assert_equal "completed", @invalid_row_statement.status
  end

  test "should mark bank statement as failed when an unexpected error occurs" do
    BankStatementImporter.stub(:new, ->(*) {
      importer = Object.new
      importer.define_singleton_method(:call) do
        raise "Unexpected error"
      end
      importer
    }) do
      assert_raises(RuntimeError) do
        ProcessBankStatementJob.perform_now(@bank_statement.id)
      end
    end
    @bank_statement.reload
    assert_equal "failed", @bank_statement.status
  end

  test "should retry when database connection cannot be established" do
    @bank_statement.file.attach(valid_csv_file)

    BankStatementImporter.stub(:new, ->(*) {
      importer = Object.new
      importer.define_singleton_method(:call) do
        raise ActiveRecord::ConnectionNotEstablished
      end
      importer
    }) do
      assert_enqueued_with(
        job: ProcessBankStatementJob,
        args: [ @bank_statement.id ]
      ) do
        ProcessBankStatementJob.perform_now(@bank_statement.id)
      end
    end
  end


  def valid_csv_file
    file_fixture("bank_statement.csv")
  end

  def invalid_row_csv_file
    file_fixture("bank_statement_with_invalid_row.csv")
  end
end
