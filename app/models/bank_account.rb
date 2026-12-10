class BankAccount < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy
  has_many :bank_statements, dependent: :destroy
  validates :bank_name, presence: true
  validates :account_type, presence: true, inclusion: { in: %w[current savings joint] }
  validates :currency, presence: true, format: { with: /\A[A-Z]{3}\z/ }

  validate :currency_must_be_valid

  private

  def currency_must_be_valid
    return if currency.blank?
    return if Money::Currency.find(currency)

    errors.add(:currency, "is not a recognised currency code")
  end
end
