class RemoveTextEmojiFromCreateaddstory < ActiveRecord::Migration[6.0]
  def change
    remove_column :bx_block_add_story_create_add_stories, :emojis, :string
    remove_column :bx_block_add_story_create_add_stories, :text, :text
  end
end
