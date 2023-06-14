# require 'rails_helper'
# RSpec.describe BxBlockChat::ChatsController, type: :controller do

  
#   before(:each) do
#     @user = FactoryBot.create(:account)
#     @token = BuilderJsonWebToken.encode(@user.id)
#     @chat_room = BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)
#   end

#   describe "#index" do
#     it "show all chat rooms" do
#       get :index, params:{ token: @token}
#       expect(response).to have_http_status :ok
#     end
#   end

#   describe '#create' do
#     context 'when updating chat name' do
#       it 'updates the chat name' do
#         post :create, params: { token: @token, chat: { name: 'New Name' } }
#         expect(response).to have_http_status(201)
#       end
#     end
#   end

#   describe "#show" do
#     it 'will show a particular chat room' do
#       get :show, params: { token: @token, id: @chat_room.id}
#       expect(response).to have_http_status(200)
#     end
#   end

#   describe "#update" do
#     context 'when updating chat name' do
#       it 'updates the chat name' do
#         put :update, params: { token: @token, id: @chat_room.id, chat: { name: 'New Name' } }
#         expect(response).to have_http_status(200)
#       end
#     end
#   end

#   describe "#read_messages" do
#     context 'update messages' do
#       let!(:user)  {create(:account)}
#       let!(:chat_room)  {BxBlockChat::Chat.create(name: "Support Group", chat_type: 1)}
#       let!(:message) { BxBlockChat::ChatMessage.create(account_id: user.id, message: "hye", is_mark_read: false, chat_id: chat_room.id) }
#       it 'will read all messages' do
#         patch :read_messages, params: { token: @token, id: chat_room.id }
#         message.reload
#         expect(response).to have_http_status(200)
#       end
#     end
#   end
# end
