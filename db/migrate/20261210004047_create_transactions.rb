class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.date :date
      t.string :description
      t.decimal :amount, precision: 12, scale: 2
      t.boolean :is_manually_edited, default: false
      t.references :bank_account, null: false, foreign_key: true
      t.references :bank_statement, null: true, foreign_key: true
      t.references :category, null: true, foreign_key: true

      t.timestamps
    end
  end
end
