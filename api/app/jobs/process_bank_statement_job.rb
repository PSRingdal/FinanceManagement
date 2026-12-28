class ProcessBankStatementJob < ApplicationJob
  queue_as :default
  retry_on ActiveRecord::ConnectionNotEstablished, wait: 5.seconds, attempts: 3 do |job, error|
    BankStatement.find(job.arguments.first).update!(status: "failed")
  end

  def perform(bank_statement_id)
    bank_statement = BankStatement.find(bank_statement_id)
    bank_statement.update(status: "processing")
    begin
      BankStatementImporter.new(bank_statement).call
      bank_statement.update(status: "completed")
    rescue ActiveRecord::ConnectionNotEstablished
      raise
    rescue StandardError
      bank_statement.update(status: "failed")
      raise
    end
  end
end
