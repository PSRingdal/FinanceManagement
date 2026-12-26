class CreateImportErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :import_errors do |t|
      t.integer :row_number, null: false
      t.string :error_type, null: false
      t.text :message, null: false
      t.references :bank_statement, null: false, foreign_key: true

      t.timestamps
    end
  end
end
