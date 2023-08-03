module BxBlockFriendlist
  class BlockedUser < ApplicationRecord
    self.table_name = :blocked_users
    belongs_to :account, class_name: 'AccountBlock::Account', foreign_key: 'account_id'
    belongs_to :blocked_account, class_name: 'AccountBlock::Account', foreign_key: 'blocked_account_id'
 
    after_create :send_block_notification

    private

    def send_block_notification
      create_notification(blocked_account, 'blocked', 'has blocked you')
    end

    def create_notification(account, notification_type, message)
      notification = BxBlockNotifications::Notification.create(
        account_id: account.id,
        contents: notification_type,
        app_url: '',
        created_by: self.account_id,
        headings: "#{self.account.first_name} #{message}"
      )
    end
 
  end
end