class BankStatement < ApplicationRecord
  belongs_to :bank_account
  has_many :transactions
  has_many :import_errors, dependent: :destroy
  has_one_attached :file

  validates :original_filename, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending processing completed failed], message: "must be pending, processing, completed or failed" }

  before_destroy :preserve_manually_edited_transactions

  private

  def preserve_manually_edited_transactions
    transactions.not_manually_edited.destroy_all
    transactions.manually_edited.update_all(bank_statement_id: nil)
  end
end
