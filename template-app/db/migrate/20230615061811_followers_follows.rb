class FollowersFollows < ActiveRecord::Migration[6.0]
  def change
    create_table 'friendships', force: :cascade do |t|
      t.integer 'account_id'
      t.integer 'friend_id'
      t.integer :status
      t.datetime 'created_at', precision: 6, null: false
      t.datetime 'updated_at', precision: 6, null: false
    end
  end
end
