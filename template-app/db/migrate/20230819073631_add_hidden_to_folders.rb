class AddHiddenToFolders < ActiveRecord::Migration[6.0]
  def change
    add_column :folders, :hidden, :boolean, default: false
  end
end
