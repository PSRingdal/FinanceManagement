class CreateBankAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :bank_accounts do |t|
      t.string :name
      t.string :bank_name
      t.string :account_type
      t.string :currency
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
