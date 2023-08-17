class CreateFolder < ActiveRecord::Migration[6.0]
  def change
    create_table :folders do |t|
      t.string :name
      t.integer :parent_folder_id

      t.timestamps
    end
  end
end
