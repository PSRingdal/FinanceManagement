class ProcessBankStatementJob < ApplicationJob
  queue_as :default

  def perform(bank_statement_id)
    bank_statement = BankStatement.find(bank_statement_id)
    bank_statement.update(status: "processing")
    begin
      BankStatementImporter.new(bank_statement).call
    rescue
      bank_statement.update(status: "failed")
      raise
    end
  end
end
