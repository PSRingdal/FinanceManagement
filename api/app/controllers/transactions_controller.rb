class TransactionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_bank_account
  before_action :set_transaction, only: [ :update ]

  def index
    transactions = @bank_account.transactions
      render json: {
        transactions: transactions.as_json(
        only: [ :id, :date, :description, :amount, :category_id, :created_at ]
      )
    }, status: :ok
  end

  def update
    if @transaction.update(transaction_params.merge(is_manually_edited: true))
      render json: {
        transaction: @transaction.as_json(
          only: [ :id, :date, :description, :amount, :category_id, :created_at, :updated_at ]
        )
      }, status: :ok
    else
      render json: {
        errors: @transaction.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  def set_bank_account
    @bank_account = current_user.bank_accounts.find(params[:bank_account_id])
  end

  def set_transaction
    @transaction = @bank_account.transactions.find(params[:id])
  end

  def transaction_params
    params.expect(transaction: [ :description, :amount, :category_id ])
  end
end
