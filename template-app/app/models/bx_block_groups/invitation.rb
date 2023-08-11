module BxBlockGroups
  class Invitation < ApplicationRecord
    self.table_name = :group_invitations
    belongs_to :account, class_name: 'AccountBlock::Account'
    belongs_to :group, class_name: 'BxBlockGroups::Group'

    def send_invite_notification(account_ids, group_id)
      group = BxBlockGroups::Group.find(group_id)
      message = "You have a new group invitation from '#{group.name}'"
      notification_type = 'Group invitation'
      created_by = BxBlockGroups::Invitation.where(group_id: group_id, is_admin: true).pluck(:account_id)
      accounts = AccountBlock::Account.where(id: account_ids)
      accounts.each do |account|
        BxBlockNotifications::Notification.create(
          headings: message,
          contents: notification_type,
          created_by: created_by.first,
          app_url: '',
          account_id: account.id
        )
      end
    end
  end
end
