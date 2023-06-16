class AddingRefToAddStory < ActiveRecord::Migration[6.0]
  def change
    add_reference :add_stories, :account, foreign_key: true
    add_reference :add_stories, :set_location, foreign_key: true
  end
end
