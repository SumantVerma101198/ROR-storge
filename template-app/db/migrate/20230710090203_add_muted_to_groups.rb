class AddMutedToGroups < ActiveRecord::Migration[6.0]
  def change
    add_column :groups, :muted, :boolean
  end
end
