class BankAccount < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy
  has_many :bank_statements, dependent: :destroy
end
