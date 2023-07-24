module BxBlockFriendlist
  class BlockUsersController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :load_account

    def index
      @blocked_users = @current_account.blocked_users
      render json: { list_of_blocked_users: @blocked_users }
    end

    def create
      return if @current_account.nil?

      begin
        blocked_account_id = params[:blocked_account_id]
        block_status = BxBlockFriendlist::BlockedUser.where(
          account_id: @current_account.id,
          blocked_account_id: blocked_account_id
        ).exists?

        if block_status
          return render json: { errors: [
            { message: 'User is already blocked.' }
          ], success: false }, status: :unprocessable_entity
        end

        blocked_user = BxBlockFriendlist::BlockedUser.new(
          account_id: @current_account.id,
          blocked_account_id: blocked_account_id
        )

        if blocked_user.save
          render json: { message: 'User blocked successfully.', blocked_user: blocked_user }
        else
          render json: { error: 'Failed to block user.' }
        end
      rescue Exception => e
        render json: { errors: e.message },
               status: :unprocessable_entity
      end
    end

    def destroy
      return if @current_account.nil?

      begin
        blocked_account_id = params[:id]
        blocked_user = BxBlockFriendlist::BlockedUser.find_by(
          account_id: @current_account.id,
          blocked_account_id: blocked_account_id
        )

        if blocked_user.nil?
          return render json: { errors: [
            { message: 'User is not blocked.' }
          ], success: false }, status: :unprocessable_entity
        end

        if blocked_user
          render json: { message: 'User unblocked successfully.', blocked_user: blocked_user }
          blocked_user.destroy
        else
          render json: { error: 'Failed to unblock user.' }
        end
      rescue Exception => e
        render json: { errors: e.message },
               status: :unprocessable_entity
      end
    end

    private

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
