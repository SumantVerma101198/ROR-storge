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

    def accept
      if @request.present?
        if @request.community_forum.admin?(current_user)
          @request.update(status: 'default', context: nil)

          accept_or_reject_request('Request accepted', 'Your request has been accepted.')
        else
          render json: { message: 'Only admin can accept the request' }, status: :unprocessable_entity
        end
      else
        render json: { message: 'Request not found' }, status: :not_found
      end
    end

    def reject
      if @request.present?
        if @request.community_forum.admin?(current_user)
          @request.update(status: 'rejected', context: nil)

        accept_or_reject_request('Request rejected', 'Your request has been rejected.')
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

          notifications = invited_accounts.map{ |account| invite_notifications('Community invitation', 'You have been invited to join the community.', account.id, current_user.id) }

          render json: { invited: invited_accounts.size, community: community, notifications: notifications }, status: :ok
        else
          render json: { message: 'Failed!' }, status: :unprocessable_entity
        end
      else
        render json: { message: 'Only admin can send invitation' }
      end
    end

    private

    def invite_notifications(headings, contents, account_id, created_by)
      BxBlockNotifications::Notification.create(
        headings: headings,
        contents: contents,
        app_url: '',
        account_id: account_id,
        created_by: created_by
      )
    end

    def accept_or_reject_request(headings, contents)
      notification = BxBlockNotifications::Notification.new(
        headings: headings,
        contents: contents,
        app_url: '',
        account_id: @request.account_id,
        created_by: current_user.id
      )

      if notification.save
        render json: {
          message: 'Request rejected',
          notification: notification
        }, status: :ok
      end
    end

    def invite_params
      params.permit(:community_forum_id, :account_id)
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
