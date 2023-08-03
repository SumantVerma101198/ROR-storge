class AddEmojiToAddstory < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_add_story_create_add_stories, :emojis, :string
  end
end
