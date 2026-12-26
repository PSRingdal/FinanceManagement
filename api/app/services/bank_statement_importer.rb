require "csv"
require "date"
require "bigdecimal"


class BankStatementImporter
  def initialize(bank_statement)
    @bank_statement = bank_statement
  end

  def call
    csv_content = @bank_statement.file.download
    table = CSV.parse(csv_content, headers: true)
    headers = table.headers
    required_headers = [ "date", "description", "paid in", "paid out" ]
    raise "Header not found" unless required_headers.all? { |header| headers.include?(header) }
    errors = []
    ActiveRecord::Base.transaction do
      table.each_with_index do |row, index|
        date = row["date"]
        description = row["description"]
        paid_in = row["paid in"]
        paid_out = row["paid out"]
        begin
          parsed_date = Date.parse(date)
        rescue ArgumentError
          errors << "Row #{index + 2}: Invalid date format."
          next
        rescue TypeError
          errors << "Row #{index + 2}: Date is missing or has an invalid value."
          next
        end
        begin
          if paid_in.present? && paid_out.present?
            errors << "Row #{index + 2}: Both paid in and paid out contain an amount."
            next
          elsif paid_in.present?
            parsed_amount = BigDecimal(paid_in)
          elsif paid_out.present?
            parsed_amount = -BigDecimal(paid_out)
          else
            errors << "Row #{index + 2}: Neither paid in nor paid out contains an amount."
            next
          end
        rescue ArgumentError
          errors << "Row #{index + 2}: Invalid amount format."
          next
        rescue TypeError
          errors << "Row #{index + 2}: Amount is missing or has an invalid value."
          next
        end
        unless description.present?
          errors << "Row #{index + 2}: Description is missing or blank."
          next
        end
        transaction = @bank_statement.bank_account.transactions.create(date: parsed_date, description: description, amount: parsed_amount, bank_statement: @bank_statement)
        unless transaction.persisted?
          transaction.errors.full_messages.each do |error|
            errors << "Row #{index + 2}: #{error}"
          end
        end
      end
    end
    errors
  end
end
