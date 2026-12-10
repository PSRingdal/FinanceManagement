class Category < ApplicationRecord
  has_many :transactions
  validates :name, presence: true
  validates :category_type, presence: true, inclusion: { in: %w[income expense], message: "must be income or expense"  }
end
