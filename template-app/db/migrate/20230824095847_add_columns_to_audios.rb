class AddColumnsToAudios < ActiveRecord::Migration[6.0]
  def change
  	add_column :audios, :title, :string
    add_column :audios, :description, :text
    add_column :audios, :folder_id, :integer
    add_column :audios, :labels, :string, array: true, default: []
  end
end
