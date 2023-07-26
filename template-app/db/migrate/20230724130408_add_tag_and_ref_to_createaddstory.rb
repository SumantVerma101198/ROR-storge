class AddTagAndRefToCreateaddstory < ActiveRecord::Migration[6.0]
  def change
    add_column :create_add_stories, :tags, :string, array: true, default: []
    add_reference :create_add_stories, :account, foreign_key: true
  end
end
