class BankStatement < ApplicationRecord
  belongs_to :bank_account
  has_many :transactions
end
