module BxBlockChat
  class MessagesController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token

    def index
      @chat = current_user.chats.find_by_id(params[:data][:attributes][:chat_id])
      unless @chat
        render json: { message: "Chat room is not valid or no longer exists" } and return
      end

      messages = @chat.messages

      render json: ::BxBlockChat::ChatMessageSerializer.new(
        messages,
        serialization_options
      ).serializable_hash, status: :ok
    end

    def create
      @chat = current_user.chats.find_by_id(params[:data][:attributes][:chat_id])
      unless @chat
        render json: {message: "Chat room is not valid or no longer exists"} and return
      end
      message = @chat.messages.new(message_params)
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

    def mute_user
      unmark_message = BxBlockChat::ChatMessage.find(params[:id])

      if unmark_message.mute == true
        render json: { message: "User is already muted" }
      else
        unmark_message.update(mute: true)
        render json: { message: "User is muted" }
      end
    end

    private

    def message_params
      params.require(:data)
            .require(:attributes).permit(:message, attachments: [])
    end
  end
end
