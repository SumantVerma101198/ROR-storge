class AddStory < ActiveRecord::Migration[6.0]
  def change
    create_table :add_stories do |t|
      t.text :text
      t.string :mention
      t.timestamps
    end
  end
end
