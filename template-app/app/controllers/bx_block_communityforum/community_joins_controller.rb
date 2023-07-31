module BxBlockCommunityforum
  class CommunityJoinsController < ApplicationController
    before_action :load_community, except: [:accept, :reject]
    before_action :load_request, only: [:accept, :reject]

    def index
      if @community.nil?
        render json: { message: 'Community does not exist' }, status: :not_found
      else
        if @community.admin?(current_user)
          pending_requests = @community.join_requests.pending
          render json: CommunityJoinSerializer.new(pending_requests).serializable_hash, status: :ok
        else
          render json: { message: 'Only admin can view pending requests' }, status: :unprocessable_entity
        end
      end
    end

    def create
      if @community.nil?
        render json: { message: 'Community does not exist' }, status: :not_found and return
      end

      if @community.joined?(current_user)
        render json: {
          message: 'Admin cannot disenroll from the community'
        }, status: :unprocessable_entity and return if @community.admin?(current_user)
        @community.join_requests.find_by(account_id: @current_user.id).update(status: 'removed', context: nil)

        render json: { message: 'Disenrolled from the community' }, status: :created
      else
        render json: { message: 'Cannot join this community. Account is blocked' },
          status: :unprocessable_entity and return if @community.blocked?(current_user)

        join_request = @community.join_requests.find_or_initialize_by(account: @current_user)
        message = 'Joined the community'

        if @community.join_request
          if join_request.pending?
            join_request.status = 'removed'
            join_request.context = nil
            message = 'Joining request removed'
          else
            join_request.status = 'pending'
            join_request.context = nil
            message = 'Joining request sent'
          end
        end

        if join_request.save
          render json: { message: message }, status: :created
        else
          render json: { message: 'Unable to send request' }, status: :unprocessable_entity
        end
      end
    end

    # def accept
    #   if @request.present?
    #     if @request.community_forum.admin?(current_user)
    #       @request.update(status: 'default', context: nil)
    #       render json: { message: 'Request accepted' }, status: :ok
    #     else
    #       render json: { message: 'Only admin can accept the request' }, status: :unprocessable_entity
    #     end
    #   else
    #     render json: { message: 'Request not found' }, status: :not_found
    #   end
    # end

    def accept
      if @request.present?
        if @request.community_forum.admin?(current_user)
          @request.update(status: 'default', context: nil)
          notification = BxBlockNotifications::Notification.new(
            headings: 'Request Accepted',
            contents: "Your request has been accepted.",
            app_url: '',
            account_id: @request.account_id,
            created_by: current_user.id
          )

          if notification.save
            # render json: { message: 'Request accepted and notification created.' }, status: :ok
            render json: {
              message: 'Request accepted',
              notification: notification
            }, status: :ok
          else
            render json: { errors: format_activerecord_errors(notification.errors) }, status: :unprocessable_entity
          end
        else
          render json: { message: 'Only admin can accept the request' }, status: :unprocessable_entity
        end
      else
        render json: { message: 'Request not found' }, status: :not_found
      end
    end


    # def reject
    #   if @request.present?
    #     if @request.community_forum.admin?(current_user)
    #       if reject_request_params[:message].blank?
    #         render json: {
    #           message: "Need a reason for rejecting joining request"
    #         }, status: :unprocessable_entity and return
    #       else
    #         @request.context = reject_request_params[:message]
    #         @request.status = 'rejected'
    #       end

    #       if @request.save
    #         render json: { message: 'Request rejected' }, status: :ok
    #       else
    #         render json: { message: "Couldn't reject the request" }, status: :unprocessable_entity
    #       end
    #     else
    #       render json: { message: 'Only admin can reject the request' }, status: :unprocessable_entity
    #     end
    #   else
    #     render json: { message: 'Request not found' }, status: :not_found
    #   end
    # end

    def reject
      if @request.present?
        if @request.community_forum.admin?(current_user)
          @request.update(status: 'rejected', context: nil)

          notification = BxBlockNotifications::Notification.new(
            headings: 'Request Rejected',
            contents: "Your request has been rejected.",
            app_url: '',
            account_id: @request.account_id,
            created_by: current_user.id
          )

          if notification.save
            # render json: { message: 'Request rejected and notification created.' }, status: :ok
            render json: {
              message: 'Request rejected',
              notification: notification
            }, status: :ok
          else
            render json: { errors: format_activerecord_errors(notification.errors) }, status: :unprocessable_entity
          end
        else
          render json: { message: 'Only admin can reject the request' }, status: :unprocessable_entity
        end
      else
        render json: { message: 'Request not found' }, status: :not_found
      end
    end

    def invite
      community = []
      @community = BxBlockCommunityforum::CommunityForum.find_by(id: invite_params[:community_forum_id])
      if @community.admin?(current_user)
        invited_account_ids = JSON.parse(invite_params[:account_id]) rescue nil
        if invited_account_ids.present?
          invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
          community.push(invited_accounts)
          render json: { invited: invited_accounts.size, community: community }, status: :ok
        else
          render json: { message: "Failed!" }, status: :unprocessable_entity
        end
      else
        render json: { message: "Only admin can send invitation" }
      end
    end

    private

    def invite_params
      params.permit(:community_forum_id,:account_id)
    end

    def community_params
      params.permit(:community_forum_id)
    end

    def load_community
      @community = BxBlockCommunityforum::CommunityForum.find_by(id: community_params[:community_forum_id])
    end

    def load_request
      @request = CommunityJoin.find_by(id: params[:id], status: 'pending')
    end

    def reject_request_params
      params.permit(:message)
    end
  end
end
