ActiveAdmin.register AccountBlock::Account, as: 'Users' do
  # menu priority: 0
  # menu false
  actions :index, :show, :destroy

  permit_params :first_name, :last_name, :full_phone_number, :country_code, :phone_number, :email, :activated, :device_id, :unique_auth_id, :password_digest, :type, :user_name, :platform, :user_type, :app_language_id, :last_visit_at, :is_blacklisted, :suspend_until, :status, :full_name, :role_id, :gender, :date_of_birth, :age, :terms_and_condition, :place, :bio, :is_private
  
  index do
    selectable_column
    id_column
    column :first_name
    column :last_name
    column :email 
    column :user_name
    column :activated
    column :created_at
    column :updated_at
    actions
  end

  filter :first_name
  filter :last_name
  filter :user_name
  filter :email
  filter :full_phone_number
  filter :activated
  filter :created_at

  member_action :destroy, method: :delete do
  account = AccountBlock::Account.find(params[:id])
  comment = BxBlockComments::Comment.where(account_id: account.id)
  push_notifications = BxBlockPushNotifications::PushNotification.where(account_id: account.id)
  group = BxBlockGroups::Invitation.where(account_id: account.id)
  notifications = BxBlockNotifications::Notification.where(account_id: account.id)
  posts = BxBlockPosts::Post.where(account_id: account.id)
  stories = BxBlockAddStory::CreateAddStory.where(account_id: account.id)
  reports = BxBlockPosts::Report.where(account_id: account.id)
  contact = BxBlockContact::Contact.where(account_id: account.id)
  community = BxBlockCommunityforum::CommunityForum.where(account_id: account.id)
  group_post = BxBlockGroups::GroupPost.where(account_id: account.id)

  comment.destroy_all if comment.present? 
  push_notifications.destroy_all if push_notifications.present?
  group.destroy_all if group.present?
  notifications.destroy_all if notifications.present?
  posts.destroy_all if posts.present?
  stories.destroy_all if stories.present?
  reports.destroy_all if reports.present?
  contact.destroy_all if contact.present?
  community.destroy_all if community.present?
  group_post.destroy_all if group_post.present?

  account.delete
  redirect_to admin_users_path, notice: "Account deleted successfully."
end

 batch_action :destroy, confirm: "Are you sure you want to delete these accounts?" do
  accounts = AccountBlock::Account.where(id:  params[:collection_selection])
  accounts.each do |account|
    comment = BxBlockComments::Comment.where(account_id: account.id)
    push_notifications = BxBlockPushNotifications::PushNotification.where(account_id: account.id)
    group = BxBlockGroups::Invitation.where(account_id: account.id)
    contact = BxBlockContact::Contact.where(account_id: account.id)
    notifications = BxBlockNotifications::Notification.where(account_id: account.id)
    posts = BxBlockPosts::Post.where(account_id: account.id)
    stories = BxBlockAddStory::CreateAddStory.where(account_id: account.id)
    reports = BxBlockPosts::Report.where(account_id: account.id)
    community = BxBlockCommunityforum::CommunityForum.where(account_id: account.id)
    group_post = BxBlockGroups::GroupPost.where(account_id: account.id)

    comment.destroy_all if comment.present?
    push_notifications.destroy_all if push_notifications.present?
    group.destroy_all if group.present?
    contact.destroy_all if contact.present?
    notifications.destroy_all if notifications.present?
    posts.destroy_all if posts.present?
    stories.destroy_all if stories.present?
    reports.destroy_all if reports.present?
    community.destroy_all if community.present?
    group_post.destroy_all if group_post.present?
    account.delete
  end

  redirect_to admin_users_path, notice: "Selected accounts have been deleted successfully."
end


  
end
