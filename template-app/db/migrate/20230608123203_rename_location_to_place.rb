class RenameLocationToPlace < ActiveRecord::Migration[6.0]
  def change
  	rename_column :accounts, :location, :place
  end
end
