module BxBlockFriendlist
  class FriendshipsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :current_user
    before_action :total_invite_count

    def index
      following = BxBlockFriendlist::Friendship.where(account_id: current_user.id)
      if following.present?
        render json: { message: 'List of friends', following: following }
      else
        render json: { message: 'No available friends' }
      end
    end

    def mutual_friends
      sort_friend_by_id = params[:id]
      if sort_friend_by_id.to_i == 1
        current_user_friends = current_user.friends
        friend_data = []
    
        current_user_friends.each do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          friend_data.push({
            id: id,
            account: friend_record,
            mutual_friends_count: mutual_friends.count,
            created_at: friend_record.created_at
          })
        end
    
        total_invite_count = total_invite_count()
        render json: {
          newest_friends: friend_data.sort_by { |f| f[:created_at] }.reverse,
          total: current_user.friends.count,
          total_invite_count: total_invite_count
        }
      elsif sort_friend_by_id.to_i == 2
        current_user_friends = current_user.friends
        friend_data = []
    
        current_user_friends.each do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          friend_data.push({
            id: id,
            account: friend_record,
            mutual_friends_count: mutual_friends.count,
            created_at: friend_record.created_at
          })
        end
        total_invite_count = total_invite_count()
        render json: {
          oldest_friends: friend_data.sort_by { |f| f[:created_at] },
          total: current_user.friends.count,
          total_invite_count: total_invite_count
        }
      else
        current_user_friends = current_user.friends
        friend_data = []
    
        current_user_friends.each do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          friend_data.push({
            id: id,
            account: friend_record,
            mutual_friends_count: mutual_friends.count,
            created_at: friend_record.created_at
          })
        end
    
        total_invite_count = total_invite_count()
        render json: {
          mutual_friends: friend_data.sort_by { |f| f[:created_at] }.reverse,
          total: current_user.friends.count,
          total_invite_count: total_invite_count
        }
      end
    end

    def destroy
      @follow = BxBlockFriendlist::Friendship.find_by(account_id: current_user.id, id: params[:id])
      unless @follow.present?
        return render json: { errors: [
          { message: 'Not following this user.' }
        ], success: false }, status: :unprocessable_entity
      end
      if @follow.destroy
        render json: { message: 'Successfully unfollowed.', success: true }, status: :ok
      else
        render json: { errors: format_activerecord_errors(@follow.errors), success: false },
               status: :unprocessable_entity
      end
    end


    def friend_profile
      friend_id = params[:id]
      friend_record = AccountBlock::Account.find_by(id: friend_id)
      friendship = BxBlockFriendlist::Friendship.find_by(account_id: current_user.id, friend_id: friend_id)

      if friend_record.present? && friendship.present?
        current_user_friends = current_user.friends
        mutual_friends = current_user_friends & friend_record.friends
        mutual_friends_count = mutual_friends.count

        render json: {
          friends_profile: friend_record,
          mutual_friends: mutual_friends,
          mutual_friends_count: mutual_friends_count,
          since: friendship.created_at
        }
      else
        render json: { message: 'Friend or friendship record not found' }, status: :not_found
      end
    end

    private

    def total_invite_count
      @incoming_requests = FriendRequest.where(receiver: current_user)
      @incoming_requests.count
    end

    def friendship_params
      params.require(:friendship).permit(:account_id, :friend_id, :status)
    end
  end
end
