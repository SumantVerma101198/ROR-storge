# frozen_string_literal: true

module BxBlockComments
  class Comment < BxBlockComments::ApplicationRecord
    self.table_name = :comments
    if ENV['TEMPLATEAPP_DATABASE']
      include PublicActivity::Model
      tracked owner: proc { |controller, model| controller&.current_user }
    end

    validates :comment, presence: true

    belongs_to :account,
      class_name: "AccountBlock::Account"

    belongs_to :post, class_name: 'BxBlockPosts::Post', foreign_key: 'commentable_id'
    has_many :taggings, as: :taggable, class_name: 'BxBlockMentionsTagging::Tagging',dependent: :destroy
    belongs_to :parent, class_name: 'BxBlockComments::Comment', optional: true
    has_many :replies, class_name: 'BxBlockComments::Comment', foreign_key: :parent_id, dependent: :destroy

    belongs_to :commentable, polymorphic: true

    after_save :create_tagging
    after_save :create_notification

    def create_tagging
      mentioned_users = AccountBlock::Account.where(user_name: comment&.scan(/@(\w+)/)&.flatten)
      mentioned_users.each do |user|
        taggings.create(taggable_type: self.class, taggable_id: self.id, account_id: user&.id) unless taggings.where(account: user).exists?
      end
    end

    def self.policy_class
      ::BxBlockComments::CommentPolicy
    end

     def create_notification
      BxBlockNotifications::Notification.create!(
        headings: "#{self.account&.user_name} has commented on your post: #{comment.match(/\b(?<!@)\w+\b/)[0]}",
        contents: "comment on Post",
        created_by: self.account,
        account_id: self.post&.account&.id)
    end
  end
end
