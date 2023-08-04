module BxBlockLike
  class Like < BxBlockLike::ApplicationRecord
    self.table_name = :likes

    belongs_to :likeable, polymorphic: true

    after_create :create_push_notification

    after_create :create_notification


    private

    def create_push_notification
      liked_type = (likeable_type == "AccountBlock::Account") ? "profile" : "post"
      account = AccountBlock::Account.find(like_by_id)
      BxBlockPushNotifications::PushNotification.create(
        account_id: like_by_id,
        push_notificable_type: "AccountBlock::Account",
        push_notificable_id: likeable.id,
        remarks: "#{account.first_name} #{account.last_name} \
                  liked your #{liked_type}"
      )
    end

    def create_notification
      user = AccountBlock::Account.find(self&.like_by_id)
      post = BxBlockPosts::Post.find_by(id: self.likeable_id)
      BxBlockNotifications::Notification.create!(headings: "#{user&.user_name} has liked your post",contents: "Like Your Post",created_by: user&.id,account_id: post&.account&.id, post_id: post&.id)
    end
  end
end
