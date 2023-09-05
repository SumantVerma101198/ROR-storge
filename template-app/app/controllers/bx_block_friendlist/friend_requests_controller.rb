module BxBlockFriendlist
  class FriendRequestsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :current_user
    before_action :set_friend_request, except: %i[index create]
    before_action :load_account
    def index
      @incoming_requests = FriendRequest.where(receiver: current_user)
      incoming_sender_ids = @incoming_requests.pluck(:sender_id)
      friend_records = AccountBlock::Account.where(id: incoming_sender_ids)
      mutual_friends = []
      if friend_records.any?
        friend_records.each do |friend_record|
          mutual_friends_data = {
            sender_id: friend_record.id,
            mutual_friends: current_user.friends & friend_record.friends
          }
          mutual_friends << mutual_friends_data
        end
      end
    
      total_invite_count = @incoming_requests.count
        response_data = @incoming_requests.map do |request|
        mutual_friends_data = mutual_friends.find { |f| f[:sender_id] == request.sender_id }
        mutual_friends_list = mutual_friends_data&.dig(:mutual_friends) || []
        {
          request: request,
          mutual_friends: mutual_friends_list,
          mutual_friends_count: mutual_friends_list.count
        }
      end
      render json: {
        incoming_requests: response_data,
        total_invite_count: total_invite_count
      }
    end
    
    def create
      return if @current_account.nil?

      begin
        receiver_id = params['receiver_id']
        @receiver_account = AccountBlock::Account.find(params[:receiver_id])
        follow = BxBlockFriendlist::Friendship.find_by(account_id: current_user.id, friend_id: receiver_id)

        request_status = FriendRequest.where(sender_id: current_user.id,
                                             receiver_id: params[:receiver_id]).pluck(:status)

        if current_user.id == receiver_id.to_i
          return render json: { errors: [
            { message: 'You cannot follow yourself.' }
          ], success: false }, status: :unprocessable_entity
        end
        
        if blocked_by_current_user?(receiver_id)
          return render json: { errors: [
            { message: 'You need to unblock the receiver before sending a friend request.' }
          ], success: false }, status: :unprocessable_entity
        end

        if request_status.present? && !follow.present?
          return render json: { errors: [
            { message: 'You already requested.' }
          ], success: false }, status: :unprocessable_entity
        end

        if follow.present?
          return render json: { errors: [
            { message: 'You already follow.' }
          ], success: false }, status: :unprocessable_entity
        end
        
        if @receiver_account.is_private
          receiver_id = params[:receiver_id]
          status = params[:status]
          @friend_request = FriendRequest.new(sender_id: current_user.id, receiver_id: receiver_id, status: status)
          if @friend_request.save
            push_notification(@friend_request)
            render json: { message: 'Friend request sent.', friend_request: @friend_request}
          else
            render json: { error: 'Failed to send friend request.' }
          end
        else
          # Create Friendship directly
          friendship = BxBlockFriendlist::Friendship.create(account_id: current_user.id, friend_id: receiver_id, status: 1)
          render json: { message: 'Friendship created.',friendship: friendship}
        end
      rescue Exception => e
        render json: { errors: e.message },
               status: :unprocessable_entity
      end
    end

    def update
      return if @current_account.nil?

      begin
        @request = BxBlockFriendlist::FriendRequest.where(
          '(sender_id = ? or receiver_id = ?)', @current_account.id, @current_account.id
        ).find_by(id: params[:id])
        if @request.blank?
          return render json: { errors: [
            { Request: 'Not found' }
          ] }, status: :not_found
        end

        if @request.status == '1'
          return render json: { errors: [
            { Request: 'You  already accepted this request' }
          ] }, status: :unprocessable_entity
        end
        if @request.update(request_params)
          if request_params[:status].to_i == 1
            friend = BxBlockFriendlist::Friendship.create(account_id: @request.sender_id, friend_id: @request.receiver_id,
                                                 status: @request.status)
            push_notification(@request)
            @request&.destroy
            render json: {message: 'You are friends now' ,friend: friend}

          elsif request_params[:status].to_i == 2
            push_notification(@request)
            @request.destroy
            render json: { message: 'Friend request declined' }
          end
        else
          render json: { errors: format_activerecord_errors(request.errors) },
                 status: :unprocessable_entity
        end
      rescue Exception => e
        render json: { errors: e.message },
               status: :unprocessable_entity
      end
    end

    def destroy
      if @friend_request.destroy
        render json: { message: 'Friend request declined.' }
      else
        render json: { error: 'Failed to decline friend request.' }
      end
    end

    private
     def push_notification(friend_request)
      if friend_request.status == nil 
      push_notification = BxBlockPushNotifications::PushNotification.create( push_notificable_id: @friend_request.id,
        push_notificable_type: @friend_request.class.name,
        account_id: @friend_request.sender_id,
        remarks: "#{@current_account.first_name} has requested to follow you"
      ) 
    elsif friend_request.status.to_i == 1
      push_notification = BxBlockPushNotifications::PushNotification.create( push_notificable_id: @friend_request.id,
        push_notificable_type: @friend_request.class.name,
        account_id: @friend_request.sender_id,
        remarks: "#{@current_account.first_name} has started following you "
      ) 
    elsif friend_request.status.to_i == 2
         push_notification = BxBlockPushNotifications::PushNotification.create( push_notificable_id: @friend_request.id,
           push_notificable_type: @friend_request.class.name,
           account_id: @friend_request.sender_id,
           remarks: "#{@current_account.first_name} has declined your follow request "
      ) 
       end
    end

    def blocked_by_current_user?(receiver_id)
      BxBlockFriendlist::BlockedUser.exists?(account_id: current_user.id, blocked_account_id: receiver_id)
    end

    def request_params
      params.require(:friend_request).permit \
        :status, :account_id
    end

    def set_friend_request
      @friend_request = FriendRequest.find(params[:id])
    end

    def load_account
      @current_account = AccountBlock::Account.find_by(id: @token.id)

      if @current_account.nil?
        render json: {
          message: "Account with id #{@token.id} doesn't exist"
        }, status: :not_found
      end
    end
  end
end
