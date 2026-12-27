require "test_helper"

class BankStatementTest < ActiveSupport::TestCase
  setup do
    @bank_account = bank_accounts(:bob_account)
  end

  def build_statement(**attrs)
    BankStatement.new({ original_filename: "bank_statement.csv", bank_account: @bank_account, status: "pending" }.merge(attrs))
  end

  test "should be valid with valid attributes" do
    bank_statement = build_statement
    assert bank_statement.valid?
  end

  test "should not be valid without an original filename" do
    bank_statement = build_statement(original_filename: "")
    assert_not bank_statement.valid?
    assert_includes bank_statement.errors[:original_filename], "can't be blank"
  end

  test "should be valid with processing status" do
    bank_statement = build_statement(status: "processing")
    assert bank_statement.valid?
  end

  test "should be valid with completed status" do
    bank_statement = build_statement(status: "completed")
    assert bank_statement.valid?
  end

  test "should be valid with failed status" do
    bank_statement = build_statement(status: "failed")
    assert bank_statement.valid?
  end

  test "should not be valid with an unrecognised status" do
    bank_statement = build_statement(status: "unknown")
    assert_not bank_statement.valid?
    assert_includes bank_statement.errors[:status], "must be pending, processing, completed or failed"
  end

  test "should not be valid without a status" do
    bank_statement = build_statement(status: "")
    assert_not bank_statement.valid?
    assert_includes bank_statement.errors[:status], "can't be blank"
  end

  test "should not be valid without a bank account" do
    bank_statement = build_statement(bank_account: nil)
    assert_not bank_statement.valid?
    assert_includes bank_statement.errors[:bank_account], "must exist"
  end

  test "should default status to pending" do
    bank_statement = BankStatement.create(original_filename: "bank_statement.csv", bank_account: @bank_account)
    assert bank_statement.persisted?
    assert_equal "pending", bank_statement.status
  end

  test "should have many transactions" do
    bank_statement = bank_statements(:december_statement)
    assert_equal 2, bank_statement.transactions.count
    assert_includes bank_statement.transactions, transactions(:grocery_payment)
    assert_includes bank_statement.transactions, transactions(:subscription_payment)
  end

  test "should destroy unedited transactions with bank statement" do
    bank_statement = build_statement
    bank_statement.save!
    bank_statement.transactions.create!(
      bank_account: @bank_account,
      date: Date.today,
      description: "Groceries",
      amount: 50
    )
    unedited = bank_statement.transactions.where(is_manually_edited: false)
    assert unedited.exists?
    bank_statement.destroy
    assert_not unedited.exists?
  end

  test "should preserve manually edited transactions when bank statement is destroyed" do
    bank_statement = build_statement
    bank_statement.save!
    edited = bank_statement.transactions.create!(
      bank_account: @bank_account,
      date: Date.today,
      description: "Groceries",
      amount: 50,
      is_manually_edited: true
    )
    assert edited.is_manually_edited
    bank_statement.destroy
    assert Transaction.exists?(edited.id)
    assert_nil edited.reload.bank_statement_id
  end
end
