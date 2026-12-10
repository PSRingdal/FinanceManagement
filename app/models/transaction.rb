class Transaction < ApplicationRecord
  belongs_to :bank_account
  belongs_to :bank_statement
  belongs_to :category
end
