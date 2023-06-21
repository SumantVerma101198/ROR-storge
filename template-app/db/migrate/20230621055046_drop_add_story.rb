class DropAddStory < ActiveRecord::Migration[6.0]
  def change
    drop_table :add_stories
  end
end
