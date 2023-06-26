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
        render json: {message: "Chat room is not valid or no longer exists"} and return
      end
      message = chat_room.messages.new(message_params)
      message.account_id = current_user.id
      if message.save
        render json: ::BxBlockChat::ChatMessageSerializer.new(
          message,
          serialization_options
        ).serializable_hash, status: :created
      else
        render json: {errors: message.errors}, status: :unprocessable_entity
      end
    end

    def all_unread_messages
      unmark_messages = BxBlockChat::ChatMessage.where(is_mark_read: false)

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
      unmark_message = BxBlockChat::ChatMessage.find(params[:id])

      if unmark_message.is_mark_read == true
        render json: { message: "Message is already readed" }
      else
        unmark_message.update(is_mark_read: true)
        render json: { message: "Message is readed" }
      end
    end

    def mute_notification
      unmark_message = BxBlockChat::ChatMessage.find(params[:id])

      if unmark_message.mute == true
        render json: { message: "Notification is already muted" }
      else
        unmark_message.update(mute: true)
        render json: { message: "Notification is muted" }
      end
    end

    # ------------------------one to one------------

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
        render json: { message: "Message is not valid or no longer exists" } and return
      end

      if message.destroy
        render json: { message: "Message deleted successfully" }, status: :ok
      else
        render json: { errors: message.errors }, status: :unprocessable_entity
      end
    end

    def read_message_one_to_one
      message = current_user.messages.find_by(id: params[:data][:attributes][:id])

      unless message
        render json: { message: "Message is not valid or no longer exists" } and return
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
        render json: { message: "Message is not valid or no longer exists" } and return
      end

      if message.mute == true
        render json: { message: "Notificaiton is already muted" }
      else
        message.update(is_mark_read: true)
        render json: { message: "Notification is muted" }
      end
    end

    private

    def message_params
      params.require(:data)
            .require(:attributes).permit(:account_id, :message, attachments: [])
    end
  end
end
