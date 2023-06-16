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
