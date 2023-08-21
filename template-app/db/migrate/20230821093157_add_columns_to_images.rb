class AddColumnsToImages < ActiveRecord::Migration[6.0]
  def change
  	add_column :images, :title, :string
    add_column :images, :description, :text
    add_column :images, :folder_id, :integer
    add_column :images, :labels, :string, array: true, default: []
  end
end
