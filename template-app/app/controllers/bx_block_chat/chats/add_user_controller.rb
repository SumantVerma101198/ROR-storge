module BxBlockChat
  module Chats
    class AddUserController < ApplicationController
      def add
        @new_cats = []
        accounts_id = JSON.parse(params[:accounts_id])
        accounts = AccountBlock::Account.where(id: accounts_id)
        if accounts.present?
          accounts.each do |account|
            chat_user = BxBlockChat::AccountsChatsBlock.new(chat_id: params[:chat_id],
              account_id: account.id)

            if chat_user.save
              @new_cats.push(chat_user.chat)
            else
              return render json: {errors: chat_user.errors}, status: :unprocessable_entity
            end
          end
          render json: ChatOnlySerializer.new(@new_cats.first, meta: {}).serializable_hash, status: :created
        else
          not_found
        end
      end
    end
  end
end
