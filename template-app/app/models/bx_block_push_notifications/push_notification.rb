module BxBlockPushNotifications
  class PushNotification < ApplicationRecord
    require 'fcm'
    self.table_name = :push_notifications

    belongs_to :push_notificable, polymorphic: true
    belongs_to :account, class_name: "AccountBlock::Account"
    validates :remarks, presence:true
    before_create :send_push_notification

    def send_push_notification
         r_id = push_notificable.receiver_id
         account = AccountBlock::Account.find_by(id:r_id)

       if push_notificable.present? && account.device_id
        # push_notificable.privacy_setting["#{notify_type}".to_sym]
        fcm_client = FCM.new("AAAAv3igk0M:APA91bGqOdJ4gBTfZ-rtHSLwQvr3gaFVpu_O6IvJwGooRPyQ51FYA4_pNMstAVPP9bgLGdzylhRklH3QWIoGiYUDi0uR99_jVWN9EfHoyV0eoIUclL9gCp08wW8WQDkcT1PMp-VdLaPv") # set your FCM_SERVER_KEY
        options = { priority: 'high',
                    data: {
                      message: remarks,
                      notify_type: "#{notify_type}",
                      account_id: account_id
                    },
                    notification: {
                    body: remarks,
                    sound: 'default'
                    }
                  }
        registration_id = account.device_id
        # A registration ID looks something like:
        #“dAlDYuaPXes:APA91bFEipxfcckxglzRo8N1SmQHqC6g8SWFATWBN9orkwgvTM57kmlFOUYZAmZKb4XGGOOL
        #9wqeYsZHvG7GEgAopVfVupk_gQ2X5Q4Dmf0Cn77nAT6AEJ5jiAQJgJ_LTpC1s64wYBvC”
        fcm_client.send(registration_id, options)
      end
    rescue Exception => e
      e
    end
  end
end
