class CreateBlockedUsers < ActiveRecord::Migration[6.0]
  def change
    create_table :blocked_users do |t|
      t.integer 'account_id'
      t.integer 'blocked_account_id'
      t.timestamps
    end
  end
end
