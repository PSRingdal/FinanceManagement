class ImportError < ApplicationRecord
  belongs_to :bank_statement
  validates :row_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :error_type, presence: true
  validates :message, presence: true
end
