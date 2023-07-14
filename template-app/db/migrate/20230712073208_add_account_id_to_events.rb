class AddAccountIdToEvents < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_settings_events, :account_id, :integer
    add_index :bx_block_settings_events, :account_id
  end
end
