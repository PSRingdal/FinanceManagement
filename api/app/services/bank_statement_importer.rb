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
          errors << { row_number: index + 2, message: "Invalid date format.", error_type: "invalid_date" }
          next
        rescue TypeError
          errors << { row_number: index + 2, message: "Date is missing or has an invalid value.", error_type: "invalid_date" }
          next
        end
        begin
          if paid_in.present? && paid_out.present?
            errors << { row_number: index + 2, message: "Both paid in and paid out contain an amount.", error_type: "conflicting_amounts" }
            next
          elsif paid_in.present?
            parsed_amount = BigDecimal(paid_in)
          elsif paid_out.present?
            parsed_amount = -BigDecimal(paid_out)
          else
            errors << { row_number: index + 2, message: "Neither paid in nor paid out contains an amount.", error_type: "missing_amount" }
            next
          end
        rescue ArgumentError
          errors << { row_number: index + 2, message: "Invalid amount format.", error_type: "invalid_amount" }
          next
        rescue TypeError
          errors << { row_number: index + 2, message: "Amount is missing or has an invalid value.", error_type: "invalid_amount" }
          next
        end
        unless description.present?
          errors << { row_number: index + 2, message: "Description is missing or blank.", error_type: "missing_description" }
          next
        end
        if @bank_statement.bank_account.transactions.where(date: parsed_date, description: description, amount: parsed_amount).exists?
          next
        else
          transaction = @bank_statement.bank_account.transactions.create(date: parsed_date, description: description, amount: parsed_amount, bank_statement: @bank_statement)
        end
        unless transaction.persisted?
          transaction.errors.full_messages.each do |error|
            errors << { row_number: index + 2, message: error, error_type: "invalid_transaction" }
          end
        end
      end
    end
    errors.each { |error| @bank_statement.import_errors.create(row_number: error[:row_number], message: error[:message], error_type: error[:error_type]) }
  end
end
