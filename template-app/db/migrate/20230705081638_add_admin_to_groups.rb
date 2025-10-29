class AddAdminToGroups < ActiveRecord::Migration[6.0]
  def change
    add_column :groups, :admin, :boolean, default: false
  end
end
