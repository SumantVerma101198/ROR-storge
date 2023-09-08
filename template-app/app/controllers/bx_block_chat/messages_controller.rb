module BxBlockChat
  class MessagesController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token

    def index
      chat_room = current_user.chats.find_by_id(params[:data][:attributes][:chat_id])
      unless chat_room
        render json: { message: "Chat room is not valid or no longer exists" } and return
      end

      messages = chat_room.messages

      render json: ::BxBlockChat::ChatMessageSerializer.new(
        messages,
        serialization_options
      ).serializable_hash, status: :ok
    end

    def create
      chat_room = current_user.chats.find_by_id(params[:data][:attributes][:chat_id])
      unless chat_room
        render json: { message: "Chat room is not valid or no longer exists" } and return
      end

      message = chat_room.messages.new(message_params)
      message.account_id = current_user.id
      if message.save
        all_accounts = chat_room.accounts

        all_accounts.each do |account|

          BxBlockPushNotifications::PushNotification.create(
            push_notificable_id: chat_room.id,
            push_notificable_type: chat_room.class.name,
            account_id: account.id,
            remarks: chat_room.name
          )
        end

        render json: ::BxBlockChat::ChatMessageSerializer.new(
          message,
          serialization_options
        ).serializable_hash, status: :created
      else
        render json: { errors: message.errors }, status: :unprocessable_entity
      end
    end

    def all_unread_messages
      unmark_messages = current_user.messages.where(is_mark_read: false)

      if unmark_messages.empty?
        render json: { message: "No unread messages" }
      else
        render json: ::BxBlockChat::ChatMessageSerializer.new(
        unmark_messages,
        serialization_options
        ).serializable_hash, status: :ok
      end
    end

    def read_particular_message
      unmark_message = current_user.messages.find(params[:id])

      if unmark_message.is_mark_read == true
        render json: { message: "Message is already readed" }
      else
        unmark_message.update(is_mark_read: true)
        render json: { message: "Message is readed" }
      end
    end

    def mute_notification
      unmark_message = current_user.messages.find(params[:id])

      if unmark_message.mute == true
        render json: { message: "Notification is already muted" }
      else
        unmark_message.update(mute: true)
        render json: { message: "Notification is muted" }
      end
    end

    def leave_chat
      chat_room = BxBlockChat::Chat.find(params[:id])

      if chat_room.accounts.include?(current_user)
        chat_room.accounts.delete(current_user)
        render json: { message: 'You have left the group.' }
      else
        render json: { message: 'You are not a member of the group.' }, status: :unprocessable_entity
      end
    end

    # ------------------------one to one (chat)------------

    def create_message_one_to_one
      receiver_id = params[:data][:attributes][:account_id]
      receiver = AccountBlock::Account.find_by(id: receiver_id)

      unless receiver
        render json: { message: "Receiver is not valid or no longer exists" } and return
      end

      message = current_user.messages.new(message_params)
      message.account_id = receiver.id

      if message.save
        render json: ::BxBlockChat::PersonalChatMessageSerializer.new(
          message,
          serialization_options
        ).serializable_hash, status: :created
      else
        render json: { errors: message.errors }, status: :unprocessable_entity
      end
    end

    def show_all_messages_one_to_one
      messages = current_user.messages.where(account_id: params[:data][:attributes][:account_id])

      render json: ::BxBlockChat::PersonalChatMessageSerializer.new(
        messages,
        serialization_options
      ).serializable_hash, status: :ok
    end

    def delete_message_one_to_one
      message = current_user.messages.find_by(id: params[:data][:attributes][:id])

      unless message
        render json: { message: "Message is not valid" } and return
      end

      if message.is_mark_read == false
        message.destroy
        render json: { message: "Message deleted successfully" }, status: :ok
      end
    end

    def read_message_one_to_one
      message = current_user.messages.find_by(id: params[:data][:attributes][:id])

      unless message
        render json: { message: "Message is no longer exists" } and return
      end

      if message.is_mark_read == true
        render json: { message: "Message is already readed" }
      else
        message.update(is_mark_read: true)
        render json: { message: "Message is readed" }
      end
    end

    def mute_message_one_to_one
      message = current_user.messages.find_by(id: params[:data][:attributes][:id])

      unless message
        render json: { message: "Sorry message is not valid or no longer exists" } and return
      end

      if message.is_mark_read == false
        if message.mute == true
          render json: { message: "Notificaiton is already muted" }
        else
          message.update(is_mark_read: true)
          render json: { message: "Notification is muted" }
        end
      end
    end

    def show_media
      media = []
      chat_room = BxBlockChat::Chat.find(params[:id])
      all_content = current_user.chats.find(chat_room.id).chat_messages
      all_content.each do|attach|
        media << attach.attachments
      end

      render json: { media: media }
    end

    def friends_for_chatting
      all_friends = current_user.friends.all

      unless all_friends
        render json: { message: "no friends are available" } and return
      end

      if all_friends.present?
        all_messages = []
        all_friends.each do |friend|
          message = friend.messages
          all_messages <<  message
        end
        render json: { all_friends: all_friends, messages: all_messages  }, status: :ok
      end
    end

    def online_friends
      online_friends = []
      all_friends = current_user.friends.all
      unless all_friends
        render json: { message: "no friends are available" } and return
      end

      if all_friends.present?
        all_friends.each do |friend|

          if friend.is_active == true
            online_friends << friend
          end
        end
        render json: { message: "online", online: online_friends}
      else
        render json: { message: "nobody is online"}
      end
    end

    def current_user_offline
      if current_user.is_active == true
        current_user.update(is_active: false)
      end
    end

    def current_user_online
      if current_user.is_active == false
        current_user.update(is_active: true)
      end
    end

    def show_all_unread_messages
      messages = current_user.messages.where(chat_id: nil, is_mark_read: false)
      render json: { message: "all unread_messages", messages: messages}
    end

    private

    def message_params
      params.require(:data)
            .require(:attributes).permit(:account_id, :message, attachments: [])
    end
  end
end
