module BxBlockFriendlist
  class FriendRequest < ApplicationRecord
    self.table_name = :friend_requests   
    belongs_to :sender, class_name: 'AccountBlock::Account', foreign_key: 'sender_id'
    belongs_to :receiver, class_name: 'AccountBlock::Account', foreign_key: 'receiver_id'
    enum status: %i[0 1 2], _prefix: :status

    scope :pending, -> { where(status: 0) }
    scope :accepted, -> { where(status: 1) }
    scope :rejected, -> { where(status: 2) }

    after_create :send_friend_request_notification, if: :private_account?
    after_update :send_friendship_notification, if: :friend_request_accepted?
    after_update :send_declined_notification, if: :friend_request_declined?

    private
    
    def private_account?
      receiver.is_private
    end

    def friend_request_accepted?
      status.to_i == 1
    end

    def friend_request_declined?
      status.to_i == 2
    end

    def send_friend_request_notification
      create_notification(receiver, 'friend_request', 'sent you a friend request')
    end

    def send_friendship_notification
      create_notification(sender, 'accept_request', 'has accepted your friend request')
    end

    def send_declined_notification
      create_notification(sender, 'declined_request', 'has declined your friend request')
    end

    def create_notification(account, notification_type , message)
      notification = BxBlockNotifications::Notification.create(
        account_id: account.id,
        contents: notification_type,
        app_url: '',
        created_by: self.sender_id,
        headings: "#{sender.first_name} #{message}"
      )
    end
  
  end
end