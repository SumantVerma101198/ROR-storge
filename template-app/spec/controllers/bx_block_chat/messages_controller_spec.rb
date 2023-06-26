# require 'rails_helper'
# RSpec.describe BxBlockChat::MessagesController, type: :controller do

<<<<<<< HEAD
  
#   before(:each) do
#     @user = FactoryBot.create(:account)
#     @token = BuilderJsonWebToken.encode(@user.id)
#     @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
#     @message = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: false, message: "hello")
#     @message1 = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: true, message: "hello world")
#   end
=======
  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
    @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
    @message = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: false, message: "hello")
    @message1 = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: true, message: "hello world")
    @read_message = BxBlockChat::ChatMessage.create(account_id: @user.id, chat_id: @chat_room.id, is_mark_read: true, mute: true, message: "Message already read.")
  end
>>>>>>> [1301046] group chat functionality

#   describe '#index' do
#     context 'when chat exists' do
#       it 'renders messages' do
#         get :index, params: { token: @token, data: { attributes: { id: @chat_room.id } } }
#         expect(response).to have_http_status(:ok)
#       end
#     end
#   end

  describe '#mute_notification' do
    it 'mute a notification' do
      get :mute_notification, params: { token: @token, id: @message.id }
      expect(response).to have_http_status(200)
    end

    it 'if already muted' do
      get :mute_notification, params: { token: @token, id: @read_message.id }
      expect(response).to have_http_status(200)
    end
  end

#   describe '#all_unread_messages' do
#     it 'getting all unread messages' do
#       get :all_unread_messages, params: { token: @token }
#       expect(response).to have_http_status(200)
#     end

#     context 'when there are no unread messages' do
#       it 'renders a json with a message indicating there are no unread messages' do
#         allow(BxBlockChat::ChatMessage).to receive(:where).and_return([])
#         get :all_unread_messages, params: { token: @token }
#         expect(response.body).to eq({ message: "No unread messages" }.to_json)
#       end
#     end
#   end

#   describe '#read_particular_message' do
#     it 'reading a particular message' do
#       get :read_particular_message, params: { token: @token, id: @message.id }
#       expect(response).to have_http_status(200)
#     end

#     it 'not reading a particular message' do
#       get :read_particular_message, params: { token: @token, id: @message1.id }
#       expect(response).to have_http_status(200)
#     end
#   end

#   describe "POST #create" do
#     it "creates a new message in the chat room" do
#       post :create, params: { token: @token, account_id: @user.id ,data: { attributes: { chat_id: @chat_room.id, message: "Good Morning", is_mark_read: false  } } }
#       expect(response).to have_http_status(200)
#     end

    it "not creates a new message in the chat room" do
      post :create, params: { data: { attributes: { chat_id: @chat_room.id  } } }
      expect(JSON.parse(response.body).first).to eq(["errors", [{"token"=>"Invalid token"}]])
    end
  end

  describe "#read_message_one_to_one" do
    it "will read a particular message" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: @message.id } } }
      expect(response).to have_http_status(200)
    end

    it "if message is not present" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: 0 } } }
      expect(response).to have_http_status(200)
    end

    it "if message is already readed" do
      get :read_message_one_to_one, params: { token: @token, data: { attributes: { id: @read_message } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#mute_message_one_to_one" do
    it "will mute a particular message" do
      get :mute_message_one_to_one, params: { token: @token, data: { attributes: { id: @message.id } } }
      expect(response).to have_http_status(200)
    end

    it "if message is not present" do
      get :mute_message_one_to_one, params: { token: @token, data: { attributes: { id: 0 } } }
      expect(response).to have_http_status(200)
    end

    it "if message is already muted" do
      get :mute_message_one_to_one, params: { token: @token, data: { attributes: { id: @read_message } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#create_message_one_to_one" do
    it "will create message between two users" do
      post :create_message_one_to_one, params: { token: @token, account_id: @user.id ,data: { attributes: { chat_id: @chat_room.id, message: "Good Morning", is_mark_read: false  } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#show_all_messages_one_to_one" do
    it 'show all unread messages' do
      get :show_all_messages_one_to_one, params: { token: @token, data: { attributes: { id: @read_message } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#delete_message_one_to_one" do
    it "when message is not present" do
      delete :delete_message_one_to_one, params: { token: @token, account_id: @user.id ,data: { attributes: { chat_id: @chat_room.id, message: "Good Morning", is_mark_read: false  } } }
      expect(response).to have_http_status(200)
    end

    it "when message is present" do
      delete :delete_message_one_to_one, params: { token: @token, data: { attributes: { id: @read_message } } }
      expect(response).to have_http_status(200)
    end
  end
end
