class AddAdminToInvitations < ActiveRecord::Migration[6.0]
  def change
    add_column :group_invitations, :is_admin, :boolean, default: false
  end
end
