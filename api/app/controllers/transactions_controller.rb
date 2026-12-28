class TransactionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_bank_account

  def index
     transactions = @bank_account.transactions
       render json: {
        transactions: transactions.as_json(
         only: [ :id, :date, :description, :amount, :category_id, :created_at ]
      )
    }, status: :ok
  end

  private

  def set_bank_account
    @bank_account = current_user.bank_accounts.find(params[:bank_account_id])
  end
end
