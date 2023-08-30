module BxBlockSettings
  class SettingsController < ApplicationController
 
    before_action :load_user, :current_user
    before_action :destroy_associated, only: [:deactivate]

    def index
      settings = Setting.all
      render json: { settings: settings, message: 'Successfully loaded' }
    end

    def password
      if @user.authenticate(setting_params[:current_password])
        @user.update(password: setting_params[:new_password], password_confirmation: setting_params[:confirm_password])
        render json: { message: 'password updated successfully'}, status: :ok
      else
        render json: { message: 'please check your current password'}
      end
    end


    def deactivate
       if @user.delete 
        render json: { message: 'account deactivated successfully'}, status: :ok
      else
        render json: { message: 'account not found'}
    end
   end

   def update_profile
      @account = AccountBlock::Account.find_by(id: @current_user.id)
      if @account.present?
        @account.update(update_params)
        render json: AccountBlock::AccountSerializer.new(@account).serializable_hash, status: :ok  
      else
        render json: {message: 'Not found any user.'}, status: :ok
      end
   end

   def load_user
      @user = AccountBlock::Account.find_by(id: current_user.id)
    end

    def show_profile
      if @user.present?
        render json: AccountBlock::AccountSerializer.new(@user).serializable_hash, status: :ok
      else
        render json: {errors: "account data does not exist"}, status: :ok
      end
    end

    def destroy_associated
      comment = BxBlockComments::Comment.where(account_id: current_user.id)
      push_notifications = BxBlockPushNotifications::PushNotification.where(account_id: current_user.id)
      group = BxBlockGroups::Invitation.where(account_id: current_user.id)
      contact = BxBlockContact::Contact.where(account_id: current_user.id)
      notifications = BxBlockNotifications::Notification.where(account_id: current_user.id)
      posts = BxBlockPosts::Post.where(account_id: current_user.id)
      reports = BxBlockPosts::Report.where(account_id: current_user.id)
      stories = BxBlockAddStory::CreateAddStory.where(account_id: current_user.id)
      community = BxBlockCommunityforum::CommunityForum.where(account_id: current_user.id)
      group_post = BxBlockGroups::GroupPost.where(account_id: current_user.id)

      comment.destroy_all if comment.present?
      push_notifications.destroy_all if push_notifications.present?
      group.destroy_all if group.present?
      contact.destroy_all if contact.present?
      notifications.destroy_all if notifications.present?
      posts.destroy_all if posts.present?
      reports.destroy_all if reports.present?
      stories.destroy_all if stories.present?
      community.destroy_all if stories.present?
      group_post.destroy_all if stories.present?
    end

    private

    def setting_params
    	params.permit(:current_password, :new_password, :confirm_password)
    end

    def update_params
      params.permit(:bio, :first_name, :last_name, :user_name, :place, :email)
    end 

  end
end
