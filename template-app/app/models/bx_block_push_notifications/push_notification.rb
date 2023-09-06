module BxBlockPushNotifications
  class PushNotification < ApplicationRecord
    require 'fcm'
    self.table_name = :push_notifications

    belongs_to :push_notificable, polymorphic: true
    belongs_to :account, class_name: 'AccountBlock::Account'
    validates :remarks, presence: true
    before_create :send_push_notification
    after_create :sending_push_notification

    def send_push_notification
      if push_notificable_type == 'BxBlockFriendlist::FriendRequest'
        r_id = push_notificable.receiver_id
        account = AccountBlock::Account.find_by(id: r_id)

      elsif push_notificable_type == 'BxBlockGroups::GroupPost'
        r_id = push_notificable.group_id
        group = BxBlockGroups::Group.find_by(id: r_id)

        account_ids = BxBlockGroups::Invitation.where(status: 1, group_id: group.id,
                                                      is_notification_enable: true).where.not(account_id: push_notificable.account_id)
                                               .pluck(:account_id)
        device_tokens = (AccountBlock::Account.where(id: account_ids).pluck(:device_token) if account_ids.present?)
      else
        r_id = push_notificable.account_id
        account = AccountBlock::Account.find_by(id: r_id)
      end

      if push_notificable.present? && push_notificable_type == 'BxBlockFriendlist::FriendRequest' || push_notificable_type == 'BxBlockGroups::Invitation'
        # push_notificable.privacy_setting["#{notify_type}".to_sym]
        fcm_client = FCM.new('AAAAv3igk0M:APA91bGqOdJ4gBTfZ-rtHSLwQvr3gaFVpu_O6IvJwGooRPyQ51FYA4_pNMstAVPP9bgLGdzylhRklH3QWIoGiYUDi0uR99_jVWN9EfHoyV0eoIUclL9gCp08wW8WQDkcT1PMp-VdLaPv') # set your FCM_SERVER_KEY
        options = { priority: 'high',
                    data: {
                      message: remarks,
                      notify_type: "#{notify_type}",
                      account_id: account_id
                    },
                    notification: {
                      body: remarks,
                      sound: 'default'
                    } }

        registration_id = account.device_token
        # A registration ID looks something like:
        # “dAlDYuaPXes:APA91bFEipxfcckxglzRo8N1SmQHqC6g8SWFATWBN9orkwgvTM57kmlFOUYZAmZKb4XGGOOL
        # 9wqeYsZHvG7GEgAopVfVupk_gQ2X5Q4Dmf0Cn77nAT6AEJ5jiAQJgJ_LTpC1s64wYBvC”
        fcm_client.send(registration_id, options) if registration_id.present?
      else
        fcm_client = FCM.new('AAAAv3igk0M:APA91bGqOdJ4gBTfZ-rtHSLwQvr3gaFVpu_O6IvJwGooRPyQ51FYA4_pNMstAVPP9bgLGdzylhRklH3QWIoGiYUDi0uR99_jVWN9EfHoyV0eoIUclL9gCp08wW8WQDkcT1PMp-VdLaPv') # set your FCM_SERVER_KEY
        options = { priority: 'high',
                    data: {
                      message: remarks,
                      notify_type: "#{notify_type}",
                      account_id: account_id
                    },
                    notification: {
                      body: remarks,
                      sound: 'default'
                    } }
        registration_ids = device_tokens
        # A registration ID looks something like:
        # “dAlDYuaPXes:APA91bFEipxfcckxglzRo8N1SmQHqC6g8SWFATWBN9orkwgvTM57kmlFOUYZAmZKb4XGGOOL
        # 9wqeYsZHvG7GEgAopVfVupk_gQ2X5Q4Dmf0Cn77nAT6AEJ5jiAQJgJ_LTpC1s64wYBvC”
        fcm_client.send(registration_ids, options) if registration_ids.compact.present?
      end
    rescue Exception => e
      e
    end

    def sending_push_notification
      if push_notificable_type == 'BxBlockChat::Chat'
        r_id = push_notificable.id
        chat_room = BxBlockChat::Chat.find_by(id: r_id)

        account_ids = BxBlockChat::Chat.where(chat_id: r_id, is_notification_enable: true).where.not(account_id: push_notificable.account_id).pluck(:account_id)
        device_tokens = (AccountBlock::Account.where(id: account_ids).pluck(:device_token) if account_ids.present?)
      end

      if push_notificable.present? && push_notificable_type == 'BxBlockChat::Chat'
        # push_notificable.privacy_setting["#{notify_type}".to_sym]
        fcm_client = FCM.new('AAAAv3igk0M:APA91bGqOdJ4gBTfZ-rtHSLwQvr3gaFVpu_O6IvJwGooRPyQ51FYA4_pNMstAVPP9bgLGdzylhRklH3QWIoGiYUDi0uR99_jVWN9EfHoyV0eoIUclL9gCp08wW8WQDkcT1PMp-VdLaPv') # set your FCM_SERVER_KEY
        options = { priority: 'high',
                    data: {
                      message: remarks,
                      notify_type: "#{notify_type}",
                      account_id: account_id
                    },
                    notification: {
                      body: remarks,
                      sound: 'default'
                    } }

        registration_id = device_tokens
        # A registration ID looks something like:
        # “dAlDYuaPXes:APA91bFEipxfcckxglzRo8N1SmQHqC6g8SWFATWBN9orkwgvTM57kmlFOUYZAmZKb4XGGOOL
        # 9wqeYsZHvG7GEgAopVfVupk_gQ2X5Q4Dmf0Cn77nAT6AEJ5jiAQJgJ_LTpC1s64wYBvC”
        fcm_client.send(registration_id, options) if registration_id.present?
      end
    rescue Exception => e
      e
    end
  end
end
