class CreateCreateAddStories < ActiveRecord::Migration[6.0]
  def change
    create_table :create_add_stories do |t|
      t.text :text
      t.string :location

      t.timestamps
    end
  end
end
