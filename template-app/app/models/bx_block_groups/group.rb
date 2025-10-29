module BxBlockGroups
  class Group < ApplicationRecord
    self.table_name = :groups 
    has_many :group_invitations, class_name: "BxBlockGroups::Invitation", dependent: :destroy
    has_many :accounts, through: :group_invitations, class_name: "AccountBlock::Account"
    has_many :group_posts, class_name: "BxBlockGroups::GroupPost", dependent: :destroy
    has_one_attached :image
    attribute :muted, :boolean
    validates :name, uniqueness: true

    def send_group_created_notification(account_ids , group)
      
      message = "You have a new group invitation from '#{name}'"
      notification_type = 'Group invitation'

      created_by = BxBlockGroups::Invitation.where(group_id: group.id, is_admin: true).pluck(:account_id)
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

    def create_post_notification(account_ids , posted_by)
      message = "'#{posted_by.user_name}' posted a post in a #{name}"
      notification_type = 'Group Post'

      accounts = AccountBlock::Account.where.not(id: posted_by.id).where(id: account_ids)
      accounts.each do |account|
      BxBlockNotifications::Notification.create(
        headings: message,
        contents: notification_type,
        created_by: posted_by.id,
        app_url: '',
        account_id: account.id
      )     
      end
    end

  end
end