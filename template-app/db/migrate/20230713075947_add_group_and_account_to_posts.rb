class AddGroupAndAccountToPosts < ActiveRecord::Migration[6.0]
  def change
    create_table :group_posts do |t|
      t.references :group, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.text :content
    end
  end
end
