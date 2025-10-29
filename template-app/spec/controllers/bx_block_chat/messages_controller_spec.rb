require 'rails_helper'
RSpec.describe BxBlockChat::MessagesController, type: :controller do

  before(:each) do
    @account = FactoryBot.create(:accounts)
    @user = FactoryBot.create(:account)
    @user1 = FactoryBot.create(:account)
    @user2 = FactoryBot.create(:account, is_active: true)
    @user3 = FactoryBot.create(:account, is_active: false)
    @token = BuilderJsonWebToken.encode(@user.id)
    @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
    @message = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: false, message: "new message")
    @message1 = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: true, message: "hello world")
    @message2 = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: nil, is_mark_read: false, message: "hello world")
    @read_message = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: true, mute: true, message: "Message already read.")
    @read_message1 = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: false, mute: true, message: "Message already read.")
    @account_chat = BxBlockChat::AccountsChatsBlock.create(account_id: @user.id, chat_id: @chat_room.id)
    @friend = BxBlockFriendlist::Friendship.create(account_id: @user.id, friend_id: @user1.id)
  end

  describe '#index' do
    context 'when chat exists' do
      it 'renders messages' do
        get :index, params: { token: @token, data: { attributes: { account_chat_id: @account_chat.id, chat_id: @chat_room.id } } }
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when chatroom does not exist' do
      it 'does not render messages' do
        get :index, params: { token: @token, data: { attributes: { account_chat_id: @account_chat.id } } }
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#mute_notification' do
    it 'mutes a notification' do
      get :mute_notification, params: { token: @token, id: @message.id }
      expect(response).to have_http_status(200)
    end

    it 'does nothing if already muted' do
      get :mute_notification, params: { token: @token, id: @read_message.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#all_unread_messages' do
    it 'gets all unread messages' do
      get :all_unread_messages, params: { token: @token }
      expect(response).to have_http_status(200)
    end

    context 'when there are no unread messages' do
      it 'renders a JSON with a message indicating there are no unread messages' do
        allow(BxBlockChat::ChatMessage).to receive(:where).and_return([])
        get :all_unread_messages, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe '#read_particular_message' do
    it 'reads a particular message' do
      get :read_particular_message, params: { token: @token, id: @message.id }
      expect(response).to have_http_status(200)
    end

    it 'does nothing if the message is already read' do
      get :read_particular_message, params: { token: @token, id: @message1.id }
      expect(response).to have_http_status(200)
    end
  end

  describe "POST #create" do
    it "creates a new message in the chat room" do
      post :create, params: { token: @token, data: { attributes: { chat_id: @chat_room.id, message: "Good Morning", is_mark_read: false } } }
      expect(response).to have_http_status(201)
    end

    it "does not create a new message in the chat room" do
      post :create, params: { token: @token, data: { attributes: { message: "Good Morning", is_mark_read: false } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#read_message_one_to_one" do
    it "reads a particular message" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: @message.id } } }
      expect(response).to have_http_status(200)
    end

    it "does nothing if the message is not present" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: 0 } } }
      expect(response).to have_http_status(200)
    end

    it "does nothing if the message is already read" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: @read_message.id } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#mute_message_one_to_one" do
    it "mutes a particular message" do
      get :mute_message_one_to_one, params: { token: @token, data: { attributes: { id: @message.id } } }
      expect(response).to have_http_status(200)
    end

    it "does nothing if the message is not present" do
      get :mute_message_one_to_one, params: { token: @token, data: { attributes: { id: 0 } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#create_message_one_to_one" do
    it "creates a message between two users" do
      post :create_message_one_to_one, params: { token: @token, data: { attributes: { chat_id: @chat_room.id, message: "Hye, everyone", is_mark_read: false, account_id: @user.id } } }
      expect(response).to have_http_status(201)
    end

    it "does not create a message between two users" do
      post :create_message_one_to_one, params: { token: @token, data: { attributes: { message: "Hye, everyone", is_mark_read: false } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#show_all_messages_one_to_one" do
    it 'shows all unread messages' do
      get :show_all_messages_one_to_one, params: { token: @token, data: { attributes: { id: @read_message.id } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#delete_message_one_to_one" do
    it "does nothing if the message is not present" do
      delete :delete_message_one_to_one, params: { token: @token, account_id: @user.id, data: { attributes: { chat_id: @chat_room.id, message: "hello afternoon, people", is_mark_read: false } } }
      expect(response).to have_http_status(200)
    end

    it "deletes the message if it is present" do
      delete :delete_message_one_to_one, params: { token: @token, data: { attributes: { id: @read_message1.id } } }
      expect(response).to have_http_status(200)
    end
  end

  describe '#leave_chat' do
    it 'removes the user from the chat' do
      request.headers.merge!({ token: @token })
      @chat_room.accounts << @account
      delete :leave_chat, params: { id: @chat_room.id }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('You have left the group.')
    end

    it 'does not removes the user from the chat' do
      request.headers.merge!({ token: @token })
      @chat_room.accounts = []
      delete :leave_chat, params: { id: @chat_room.id }
      expect(response).to have_http_status(422)
    end
  end

  describe '#show_media' do
    @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
    it 'returns JSON with media attachments' do

      get :show_media, params: { token: @token, id: @chat_room.id }

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to eq('application/json; charset=utf-8')
      json_response = JSON.parse(response.body)
      expect(json_response).to have_key('media')
      expect(json_response['media']).to be_an(Array)

    end
  end

  describe '#friends_for_chatting' do
    context 'when user has friends' do
      it 'returns all friends ' do
        get :friends_for_chatting, params: { token: @token, id: @friend.id }
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#online_friends' do
    context ' show all online friends' do
      it 'returns all friends ' do
        get :online_friends, params: { token: @token, id: @friend.id }
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "#current_user_offline" do
    it 'making user offline' do
      put :current_user_offline, params: { token: @token, id: @user2.id }
      expect(response).to have_http_status(204)
    end
  end

  describe "#current_user_online" do
    it 'making user online' do
      put :current_user_online, params: { token: @token, id: @user3.id }
      expect(response).to have_http_status(204)
    end
  end

  describe "#show_all_unread_messages" do
    it 'showing all unread messages' do
      get :show_all_unread_messages, params: { token: @token, id: @message2 }
      expect(response).to have_http_status(200)
    end
  end
end

