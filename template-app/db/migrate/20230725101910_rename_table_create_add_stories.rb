class RenameTableCreateAddStories < ActiveRecord::Migration[6.0]
  def self.up
    rename_table :create_add_stories, :bx_block_add_story_create_add_stories
  end

  def self.down
    rename_table :bx_block_add_story_create_add_stories, :create_add_stories
  end
end
