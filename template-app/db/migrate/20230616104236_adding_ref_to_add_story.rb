class AddingRefToAddStory < ActiveRecord::Migration[6.0]
  def change
    unless column_exists?(:add_stories, :account_id)
      add_reference :add_stories, :account, foreign_key: true
    end

    unless column_exists?(:add_stories, :set_location_id)
      add_reference :add_stories, :set_location, foreign_key: true
    end
  end
end