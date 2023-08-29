class CreateVideosForContentManagement < ActiveRecord::Migration[6.0]
  def change
    create_table :videos do |t|
      t.string :title
      t.text :description
      t.integer :folder_id

      t.timestamps
    end
  end
end
