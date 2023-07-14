module BxBlockGroups
  class GroupsController < ApplicationController
    before_action :current_user
    before_action :check_is_admin, only: [:send_invite, :destroy, :update]
    before_action :set_group, only: %i[show edit update destroy group_info mute unmute check_is_admin]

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
      groups_data = @groups.map do |group|
        {
          id: group.id,
          name: group.name,
          image: url_for(group.image)
        }
      end
      render json: { message: 'general List of groups', groups: groups_data }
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
        invite_accounts(params[:account_ids]) if params[:account_ids].present?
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

          BxBlockGroups::Invitation.create(group_id: @group.id, account: account)
          # Push notification logic
        end
      end
    end

    def send_invite
      account_ids = params[:account_ids]
      group_id = params[:group_id]
      accounts = AccountBlock::Account.where(id: account_ids)
      requested_accounts = []

      accounts.each do |account|
        invitation = BxBlockGroups::Invitation.find_by(group_id: group_id, account_id: account.id)

        if invitation.present?
          requested_accounts << invitation.account_id
        else
          @invitations = BxBlockGroups::Invitation.create(group_id: group_id, account: account)
          # Push notification logic
        end
      end

      render json: { message: 'Invitations were sent successfully.', Already_requested_accounts: requested_accounts , invitation: @invitations }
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

      if group.muted == true
        render json: { message: 'group is already muted' }
      else
        group.update(muted: true)
        render json: { message: 'Group muted successfully.' }
      end
    end

    def unmute
      group = Group.find(params[:id])

      if group.muted == false
        render json: { message: 'group is already unmuted' }
      else
        group.update(muted: false)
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
      if invitation.present?
        if status.to_i == 1
          invitation.update(status: 1)
          # @group = invitation.group
          # @group.accounts << invitation.account
          render json: { message: 'Invitation accepted. User was successfully added to the group.' }
        elsif status.to_i == 2
          invitation.update(status: 2)
          render json: { message: 'invitations rejected by user.' }
        elsif status.to_i == 3
          invitation.update(status: nil)
          render json: { message: 'Request rejection undone.' }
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
          errors: [{message: "Only group admin has permission for this"}]
        }, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @group.present?
         @group.update(group_params)
        render json: { message: 'Group was successfully updated.',group: @group }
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
        render json: { message: 'You have left the group.' }
      else
        render json: { message: 'You are not a member of the group.' }, status: :unprocessable_entity
      end
    end

    # def add_member
    #   account = AccountBlock::Account.find(params[:account_id])

    #   if @group.accounts.include?(account)
    #     redirect_to @group, alert: 'User is already a member of the group.'
    #   else
    #     @group.accounts << account
    #     redirect_to @group, notice: 'User was successfully added to the group.'
    #   end
    # end

    # def remove_member
    #   account = AccountBlock::Account.find(params[:account_id])

    #   if @group.members.include?(account)
    #     @group.accounts.delete(account)
    #     redirect_to @group, notice: 'User was successfully removed from the group.'
    #   else
    #     redirect_to @group, alert: 'User is not a member of the group.'
    #   end
    # end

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
    #  def group_update_params
    #       params.require(:group).permit(:name, account_ids: [])
    #     end
  end
end
