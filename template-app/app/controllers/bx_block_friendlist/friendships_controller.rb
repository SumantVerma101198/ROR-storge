module BxBlockFriendlist
  class FriendshipsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :current_user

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
        friend_list = []
        current_user_friends.map do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          friend_list.push([id, mutual_friends.count , friend_record.created_at])
        end
        render json: { newest_friends: current_user_friends.order(created_at: :desc), count: friend_list.sort , total:current_user.friends.count  }
      elsif sort_friend_by_id.to_i == 2
        current_user_friends = current_user.friends
        friend_list = []
        current_user_friends.map do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          friend_list.push([id, mutual_friends.count , friend_record.created_at])
        end
        render json: { oldest_friends: current_user_friends.order(created_at: :asc), count: friend_list.sort , total:current_user.friends.count }
      else
        current_user_friends = current_user.friends
        friend_list = []
        mutual_list = []
        current_user_friends.map do |friend|
          friend_record = AccountBlock::Account.find_by(id: friend.id)
          mutual_friends = current_user_friends & friend_record.friends
          id = friend.id
          mutual_list.push(mutual_friends)
          friend_list.push([id, mutual_friends.count])
        end
        unique_mutual_list = mutual_list.flatten
        render json: { mutual_friends: unique_mutual_list.uniq, count: friend_list.sort , total:current_user.friends.count}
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

    private

    def friendship_params
      params.require(:friendship).permit(:account_id, :friend_id, :status)
    end
  end
end
