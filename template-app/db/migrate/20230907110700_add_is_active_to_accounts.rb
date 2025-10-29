class AddIsActiveToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :is_active, :boolean, default: false
  end
end
