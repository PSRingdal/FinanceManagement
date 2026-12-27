class Transaction < ApplicationRecord
  belongs_to :bank_account
  belongs_to :bank_statement, optional: true
  belongs_to :category, optional: true

  validates :date, presence: true
  validates :description, presence: true
  validates :amount, presence: true, numericality: { other_than: 0, message: "can't be zero" }

  scope :manually_edited, -> { where(is_manually_edited: true) }
  scope :not_manually_edited, -> { where(is_manually_edited: false) }

end
