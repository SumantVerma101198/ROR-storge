class Addrefposttooriginalpost < ActiveRecord::Migration[6.0]
  def change
    add_column :posts, :original_post_id, :integer
    add_index :posts, :original_post_id
  end
end
