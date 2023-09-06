module BxBlockGroups
  class GroupsController < ApplicationController
    require 'fcm'
    before_action :current_user
    before_action :check_is_admin, only: %i[send_invite destroy update]
    before_action :set_group, only: %i[show edit update destroy group_info mute unmute check_is_admin send_invite]

    def index
      @groups = current_user.groups.includes(:accounts)
      case params[:sort]
      when 'newest'
        @groups = @groups.order(created_at: :desc)
      when 'oldest'
        @groups = @groups.order(created_at: :asc)
      when 'az'
        @groups = @groups.order(name: :asc)
      end
      groups_data = @groups.map do |group|
        account_ids = BxBlockGroups::Invitation.where(status: 1, group_id: group.id).pluck(:account_id)
        accounts = group.accounts.where(id: account_ids)

        {
          id: group.id,
          name: group.name,
          admin: group.admin,
          image: url_for(group.image),
          count: accounts.count - 1,
          accounts: accounts.map do |account|
            {
              id: account.id,
              name: account.first_name
            }
          end
        }
      end

      render json: { message: 'List of groups', groups: groups_data }
    end

    def general
      @groups = current_user.groups.includes(:accounts)
      case params[:sort]
      when 'newest'
        @groups = @groups.order(created_at: :desc)
      when 'oldest'
        @groups = @groups.order(created_at: :asc)
      when 'az'
        @groups = @groups.order(name: :asc)
      end

      @invitations_count = BxBlockGroups::Invitation.where(account_id: current_user.id, is_admin: false, status: nil).count
      groups_data = @groups.map do |group|
        {
          id: group.id,
          name: group.name,
          image: url_for(group.image)
        }
      end
      render json: { message: 'general List of groups', groups: groups_data , invitations_count: @invitations_count}
    end

    def group_info
      account_ids = BxBlockGroups::Invitation.where(status: 1, group_id: @group.id).pluck(:account_id)
      members = @group.accounts.where(id: account_ids)

      group_data = {
        id: @group.id,
        name: @group.name,
        admin: @group.admin,
        image: url_for(@group.image),
        members: members.map { |member| { id: member.id, name: member.first_name } }
      }

      render json: { message: 'Group information', group: group_data }
    end

    def invitations
      @invitations = BxBlockGroups::Invitation.where(account_id: current_user.id, is_admin: false, status: nil)
      render json: { message: 'List of Invitations', invitations: @invitations, count: @invitations.count }
    end

    def show
      account_ids = BxBlockGroups::Invitation.where(status: 1, group_id: @group.id).pluck(:account_id)
      members = @group.accounts.where(id: account_ids)
      found_member = members.find { |account| account.id == current_user.id }
      posts = @group.group_posts
      if found_member
        group_data = {
          id: @group.id,
          name: @group.name,
          image: url_for(@group.image),
          member_count: members.count,
          post_count: posts.count,
          members: members.map { |member| { id: member.id, name: member.first_name } },
        posts: posts.map { |post| { id: post.id, content: post.content, images: post.images.map { |image| url_for(image) } , videos: post.videos.map { |video| url_for(video) }} }
        }

        render json: { message: 'Group information', group: group_data }
      else
        render json: { message: 'You are not a member of this group' }, status: :unprocessable_entity
      end
    end

    def new
      @group = Group.new
    end

    def create
      @group = Group.new(group_params)
      @group.image.attach(params[:image])
      if @group.save
        invitation = BxBlockGroups::Invitation.create(group_id: @group.id, account_id: current_user.id, status: 1,
                                                      is_admin: true)
        invite_accounts(JSON.parse(params[:account_ids])) if params[:account_ids].present?
        account_ids =  params[:account_ids]
        @group.send_group_created_notification(account_ids, @group)
        render json: GroupSerializer.new(@group).serializable_hash, status: :ok
      else
        render json: { errors: @group.errors }, status: :unprocessable_entity
      end
    end

    def invite_accounts(account_ids)
      accounts = AccountBlock::Account.where(id: account_ids)
      if accounts.present?
        accounts.each do |account|
          invitation = BxBlockGroups::Invitation.find_by(group_id: @group.id, account_id: account.id)
          next if invitation.present?

          invitation = BxBlockGroups::Invitation.create(group_id: @group.id, account: account)

            BxBlockPushNotifications::PushNotification.create(push_notificable_id: invitation.id,
            push_notificable_type: invitation.class.name,
            account_id: invitation.account_id,
            remarks: "You have a new group invitation from #{@group.name}")
        end
      end
    end

    def send_invite
      account_ids = params[:account_ids]
      group_id = params[:id]
      accounts = AccountBlock::Account.where(id: account_ids)
      requested_accounts = []
      invitations = []

      accounts.each do |account|
        invitation = BxBlockGroups::Invitation.find_by(group_id: group_id, account_id: account.id)

        if invitation.present?
          requested_accounts << invitation.account_id
        else
          @invitation = BxBlockGroups::Invitation.create(group_id: group_id, account: account)
          invitations << @invitation
            BxBlockPushNotifications::PushNotification.create(push_notificable_id: @invitation.id,
            push_notificable_type: @invitation.class.name,
            account_id: @invitation.account_id,
            remarks: "You have a new group invitation from #{@group.name}")           
        end
      end
      @invitation.send_invite_notification(account_ids, @invitation.group_id) if @invitation.present?
      render json: { message: 'Invitations were sent successfully.', Already_requested_accounts: requested_accounts,
                     invitations: invitations }
    end

    def create_post
      @group = Group.find(params[:id])
      @post = @group.group_posts.new(post_params)
      @post.images.attach(params[:images])
      @post.videos.attach(params[:videos])

      account_ids = BxBlockGroups::Invitation.where(status: 1, group_id: @group.id).pluck(:account_id)
      accounts = @group.accounts.where(id: account_ids)

      found_member = accounts.find { |account| account.id == current_user.id }

      if found_member
        @post.account = current_user
        if @post.save
          @group.create_post_notification(account_ids, current_user)
            BxBlockPushNotifications::PushNotification.create(push_notificable_id: @post.id,
            push_notificable_type: @post.class.name,
            account_id: @post.account_id,
            remarks: "#{current_user.first_name} posted a post in a group ")
          render json: BxBlockGroups::GroupPostSerializer.new(@post), status: :created
        else
          render json: { errors: @post.errors }, status: :unprocessable_entity
        end
      else
        render json: { message: 'You are not a member of this group' }, status: :unprocessable_entity
      end
    end

    
    def mute
      group = Group.find(params[:id])
      group_member = BxBlockGroups::Invitation.find_by(group_id: group.id, account_id: current_user.id, status: 1)
      if group_member.is_notification_enable == false
        render json: { message: 'group is already muted' }
      else
        group_member.update(is_notification_enable: false)
        render json: { message: 'Group muted successfully.' }
      end
    end

    def unmute
      group = Group.find(params[:id])
      group_member = BxBlockGroups::Invitation.find_by(group_id: group.id, account_id: current_user.id, status: 1)
      if group_member.is_notification_enable == true
        render json: { message: 'group is already unmuted' }
      else
        group_member.update(is_notification_enable: true)
        render json: { message: 'Group unmuted successfully.' }
      end
    end

    def search_accounts
      query = params[:query]
      accounts = AccountBlock::Account.where('first_name LIKE :query OR last_name LIKE :query', query: "%#{query}%")
      render json: { accounts: accounts }
    end

    def accept_invitation
      invitation = BxBlockGroups::Invitation.find_by(id: params[:invitation_id])
      status = params[:status]
      @account_id = BxBlockGroups::Invitation.where(group_id: invitation.group_id, is_admin: true).pluck(:account_id) if invitation.present?
      if invitation.present?
        if status.to_i == 1
          invitation.update(status: 1)
          BxBlockNotifications::Notification.create!(
						headings: "Invite Accepted",
						contents: "#{current_user.user_name} accepted your group invite.",
            created_by: current_user.id,
            app_url: '',
						account_id: @account_id.first)
          render json: { message: 'Invitation accepted. User was successfully added to the group.',
                         invitation: invitation }
        elsif status.to_i == 2
          invitation.update(status: 2)
          BxBlockNotifications::Notification.create!(
						headings: "Invite Rejected",
						contents: "#{current_user.user_name} rejected your group invite.",
            created_by: current_user.id,
            app_url: '',
						account_id: @account_id.first)
          render json: { message: 'invitations rejected by user.', invitation: invitation }
        elsif status.to_i == 3
          invitation.update(status: nil)
          render json: { message: 'Request rejection undone.', invitation: invitation }
        end
      else
        render json: { message: 'invalid invitations.' }
      end
    end

    def check_is_admin
      @group = params[:id]
      invitation = BxBlockGroups::Invitation.find_by(group_id: @group.to_i, account_id: current_user.id, status: 1,
                                                     is_admin: true)
      unless invitation.present?
        render json: {
          errors: [{ message: 'Only group admin has permission for this' }]
        }, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @group.present?
        @group.update(group_params)
        render json: { message: 'Group was successfully updated.', group: @group }
      else
        render json: { message: 'Group not found.' }
      end
    end

    def destroy
      if @group.present?
        @group.destroy
        render json: { message: 'Group was successfully destroyed.' }
      else
        render json: { message: 'Group not found' }
      end
    end

    def leave_group
      @group = Group.find(params[:id])

      if @group.accounts.include?(current_user)
        @group.accounts.delete(current_user)
        render json: { message: 'You have left the group.', group: @group }
      else
        render json: { message: 'You are not a member of the group.' }, status: :unprocessable_entity
      end
    end

    private

    def set_group
      @group = Group.find(params[:id])
    end

    def group_params
      params.permit(:name)
    end

    def post_params
      params.permit(:content)
    end
  end
end
