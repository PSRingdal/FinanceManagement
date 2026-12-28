class BankStatementsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_bank_account
  before_action :set_bank_statement, only: [ :show, :destroy ]

  def index
    bank_statements = @bank_account.bank_statements
       render json: {
        bank_statements: bank_statements.as_json(
         only: [ :id, :original_filename, :status, :created_at ]
      )
    }, status: :ok
  end

  def create
    file = params[:file]

    return unless valid_file?(file)

    bank_statement = @bank_account.bank_statements.new
    bank_statement.original_filename = file.original_filename
    bank_statement.file.attach(file)

    if bank_statement.save
      ProcessBankStatementJob.perform_later(bank_statement.id)
      render json: {
        bank_statement: bank_statement.as_json(
          only: [ :id, :original_filename, :status, :created_at ]
        )
      }, status: :created
    else
      render json: { errors: bank_statement.errors },
        status: :unprocessable_entity
    end
  end

  def show
    import_errors = @bank_statement.import_errors
     render json: {
        bank_statement: @bank_statement.as_json(
         only: [ :id, :original_filename, :status, :created_at ]
      ),
       import_errors: import_errors.as_json(
         only: [ :row_number, :message, :error_type ]
      )
    }, status: :ok
  end

  def destroy
    if @bank_statement.destroy
      render json: {
        id: @bank_statement.id, message: "Bank statement successfully deleted" }, status: :ok
    else
      render json: { errors: @bank_statement.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_bank_account
    @bank_account = current_user.bank_accounts.find(params[:bank_account_id])
  end

  def set_bank_statement
    @bank_statement = @bank_account.bank_statements.find(params[:id])
  end

  def valid_file?(file)
    unless file.present?
      render json: { errors: "A file is required" },
        status: :unprocessable_entity
      return false
    end

    unless file.content_type == "text/csv"
      render json: { errors: "Only CSV files are allowed" },
        status: :unprocessable_entity
      return false
    end

    unless file.original_filename.downcase.end_with? ".csv"
      render json: { errors: "Only CSV files are allowed" },
        status: :unprocessable_entity
      return false
    end


    unless file.size <= 5.megabytes
      render json: { errors: "File must not exceed 5 MB" },
        status: :unprocessable_entity
      return false
    end

    true
  end
end
