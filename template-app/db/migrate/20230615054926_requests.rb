class Requests < ActiveRecord::Migration[6.0]
  def change
    create_table 'friend_requests', force: :cascade do |t|
      t.integer 'sender_id'
      t.integer 'receiver_id'
      t.integer :status, default: nil
      t.datetime 'created_at', precision: 6, null: false
      t.datetime 'updated_at', precision: 6, null: false
    end
  end
end
