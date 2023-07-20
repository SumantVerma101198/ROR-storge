class AddIsNotificationEnableToGroupInvitations < ActiveRecord::Migration[6.0]
  def change
    add_column :group_invitations, :is_notification_enable, :boolean, default: true
  end
end
