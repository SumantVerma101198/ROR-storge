class CreateBxBlockSettingsInvitations < ActiveRecord::Migration[6.0]
  def change
    create_table :bx_block_settings_invitations do |t|
      # t.references :account, null: false, foreign_key: true
      t.integer :status, default: 0
      t.timestamps
    end
  end
end
