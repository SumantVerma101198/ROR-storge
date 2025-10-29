class Document < ActiveRecord::Migration[6.0]
  def change
    create_table :documents do |t|
      t.string :title
      t.string :description
      t.integer :folder_id

      t.timestamps
    end
  end
end
