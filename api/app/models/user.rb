class User < ApplicationRecord
  has_many :bank_accounts, dependent: :destroy
  has_many :bank_statements, through: :bank_accounts
  has_many :transactions, through: :bank_accounts
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :timeoutable
end
