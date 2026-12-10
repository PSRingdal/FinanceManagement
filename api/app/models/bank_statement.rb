class BankStatement < ApplicationRecord
  belongs_to :bank_account
  has_many :transactions

  validates :original_filename, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending processing completed failed], message: "must be pending, processing, completed or failed" }
end
