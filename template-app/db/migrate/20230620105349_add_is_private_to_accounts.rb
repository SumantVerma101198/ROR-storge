class AddIsPrivateToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :is_private, :boolean, default: false
  end
end
