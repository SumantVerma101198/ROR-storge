class AddaddStoryTable < ActiveRecord::Migration[6.0]
  def change
    unless ActiveRecord::Base.connection.table_exists?(:add_stories)
      create_table :add_stories do |t|
        t.text :text
        t.string :mention

        t.timestamps
      end
    end
  end
end
