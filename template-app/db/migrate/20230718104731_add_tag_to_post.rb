class AddTagToPost < ActiveRecord::Migration[6.0]
  def change
    add_column :posts, :tags, :string, array: true, default: []
  end
end
