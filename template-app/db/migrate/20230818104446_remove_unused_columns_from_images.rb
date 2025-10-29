class RemoveUnusedColumnsFromImages < ActiveRecord::Migration[6.0]
  def change
  	remove_column :images, :attached_item_id
    remove_column :images, :attached_item_type
    remove_column :images, :image
  end
end
