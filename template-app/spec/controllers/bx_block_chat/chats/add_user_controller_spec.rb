require 'rails_helper'
RSpec.describe BxBlockChat::Chats::AddUserController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @account1 = FactoryBot.create(:account)
    @account2 = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
    @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
    @chat_user = BxBlockChat::AccountsChatsBlock.create(chat_id: @chat_room.id, account_id: @user.id)
  end

  describe "#add" do
    it "will add users in group" do
      post :add, params: { token: @token, accounts_id: [@account1.id, @account2.id].to_json, chat_id: @chat_room.id }
      expect(response).to have_http_status(201)
    end

    it "will not add users in group" do
      post :add, params: { token: @token, accounts_id: [0, 0].to_json }
      expect(response).to have_http_status(404)
    end
  end
end
