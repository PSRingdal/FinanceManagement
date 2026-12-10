class ChangeDefaultStatusOnBankStatements < ActiveRecord::Migration[8.1]
  def change
    change_column :bank_statements, :status, :string, default: "pending"
  end
end
