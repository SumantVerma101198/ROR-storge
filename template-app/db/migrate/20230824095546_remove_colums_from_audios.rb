class RemoveColumsFromAudios < ActiveRecord::Migration[6.0]
  def change
  	remove_column :audios, :attached_item_id
    remove_column :audios, :attached_item_type
    remove_column :audios, :audio
  end
end
