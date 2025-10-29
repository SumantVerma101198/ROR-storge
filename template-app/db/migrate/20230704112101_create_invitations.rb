class CreateInvitations < ActiveRecord::Migration[6.0]
  def change
    create_table :group_invitations do |t|
      t.references :account, null: false, foreign_key: true
      t.references :group, null: false , foreign_key: true
      t.integer :status, default: nil
      t.timestamps
    end
  end
end
