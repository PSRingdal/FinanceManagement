class Transaction < ApplicationRecord
  belongs_to :bank_account
  belongs_to :bank_statement, optional: true
  belongs_to :category, optional: true

  validates :date, presence: true
  validates :description, presence: true
  validates :amount, presence: true, numericality: { other_than: 0, message: "can't be zero" }
end
