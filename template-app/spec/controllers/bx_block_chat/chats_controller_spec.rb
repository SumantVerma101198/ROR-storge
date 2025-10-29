require 'rails_helper'
RSpec.describe BxBlockChat::ChatsController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
    @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
  end

  describe "#index" do
    it "shows all chat rooms" do
      get :index, params: { token: @token }
      expect(response).to have_http_status(:ok)
    end
  end

  describe '#create' do
    context 'not creating chat name' do
      it 'does not creates the chat name' do
        account_ids = [1, 2, 3]
        accounts_json = account_ids.to_json

        post :create, params: { token: @token, chat: { name: 'New Name' }, accounts_id: accounts_json }
        expect(response).to have_http_status(404)
      end
    end

    context 'creating chat name' do
      it 'creates the chat name' do
        user1 = FactoryBot.create(:account)
        user2 = FactoryBot.create(:account)
        user3 = FactoryBot.create(:account)
        account_ids = [user1.id, user2.id, user3.id]
        accounts_json = account_ids.to_json

        post :create, params: { token: @token, chat: { name: 'New Group' }, accounts_id: accounts_json }
        expect(response).to have_http_status(201)
      end
    end
  end

  describe "#show" do
    it 'shows a particular chat room' do
      get :show, params: { token: @token, id: @chat_room.id }
      expect(response).to have_http_status(200)
    end
  end

  describe "#update" do
    context 'when updating chat name' do
      it 'updates the chat name' do
        put :update, params: { token: @token, id: @chat_room.id, chat: { name: 'New Name' } }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#read_messages" do
    let!(:message) { BxBlockChat::ChatMessage.create(account_id: @user.id, message: "hye", is_mark_read: false, chat_id: @chat_room.id) }

    it 'reads all messages' do
      put :read_messages, params: { token: @token, chat_id: @chat_room.id }
      message.reload
      expect(response).to have_http_status(200)
    end
  end

  describe "#search" do
    it "searches in chats" do
      get :search, params: { token: @token, query: "music" }
      expect(response).to have_http_status(200)
    end
  end

  describe "#search_messages" do
    it "searches messages" do
      get :search_messages, params: { token: @token, query: "music" }
      expect(response).to have_http_status(200)
    end
  end

  describe "#history" do
    it "checks for history" do
      get :history, params: { token: @token, account_id: @user.id }
      expect(response).to have_http_status(200)
    end
  end
end
