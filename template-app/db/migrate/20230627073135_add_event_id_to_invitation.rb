class AddEventIdToInvitation < ActiveRecord::Migration[6.0]
  def change
  	add_column :bx_block_settings_invitations, :event_id, :bigint
  	add_column :bx_block_settings_invitations, :account_id, :bigint
  end
end
