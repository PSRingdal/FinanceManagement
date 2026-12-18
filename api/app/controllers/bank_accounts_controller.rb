class BankAccountsController < ApplicationController
  before_action :authenticate_user!

 def create
  bank_account = current_user.bank_accounts.new(bank_account_params)

  if bank_account.save
    render json: {
      bank_account: bank_account.as_json(
      only: [ :id, :name, :bank_name, :currency, :account_type ]
    )
  }, status: :created
  else
    render json: { errors: bank_account.errors }, status: :unprocessable_entity
  end
 end

  private

  def bank_account_params
    params.expect(bank_account: [ :bank_name, :account_type, :currency, :name ])
  end
end
