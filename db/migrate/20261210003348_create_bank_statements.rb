class CreateBankStatements < ActiveRecord::Migration[8.1]
  def change
    create_table :bank_statements do |t|
      t.string :original_filename
      t.string :status
      t.references :bank_account, null: false, foreign_key: true

      t.timestamps
    end
  end
end
