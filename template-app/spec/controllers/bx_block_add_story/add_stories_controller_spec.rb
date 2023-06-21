# require 'rails_helper'
# RSpec.describe BxBlockAddStory::AddStoriesController, type: :controller do

#   let(:account) { FactoryBot.create(:account) }
#   let(:add_story) { FactoryBot.create(:add_story) }
#   let(:insert_location) { FactoryBot.create(:insert_location) }

#   describe '#index' do
#     context 'when stories are present' do
#       let!(:stories) { create_list(:add_story, 3) }

#       it 'renders all stories' do
#         get :index
#         expect(response).to have_http_status(:ok)
#       end
#     end

#     context 'when stories are not present' do
#       it 'renders empty message' do
#         get :index
#         expect(response).to have_http_status(:ok)
#         expect(JSON.parse(response.body)).to eq({ 'message' => 'Stories are empty' })
#       end
#     end
#   end

#   describe '#create' do
#     it 'will create stories' do
#       params = {
#         data: {
#           attributes: {
#             text: "Hello",
#             mention: "@wayne",
#             account_id: account.id,
#             insert_location_id: insert_location.id
#           }
#         }
#       }
#       post :create, params: params
#       expect(response).to have_http_status(201)
#     end

#     it 'will not create stories' do
#       params = {
#         data: {
#           attributes: {
#             text: "task master",
#             mention: "@alfred",
#           }
#         }
#       }
#       post :create, params: params
#       expect(response).to have_http_status(422)
#     end
#   end

#   describe "#show" do
#     it 'will show a particular story' do
#       get :show, params: { id: add_story.id }
#       expect(response).to have_http_status(200)
#     end

#     it 'will not show a particular story' do
#       get :show, params: { id: 0 }
#       expect(JSON.parse(response.body).first).to eq(["message", "Following story not present"])
#     end
#   end

#   describe "#update " do
#     it 'will update a story' do
#       put :update, params: { id: add_story.id, "data": { "attributes": {"text": "New data", "mention": "@evans","account_id": account.id }}}
#       expect(response).to have_http_status(200)
#     end

#     context 'when the story fails to update' do
#       let(:add_story_double) { instance_double(BxBlockAddStory::AddStory) }

#       before do
#         allow(BxBlockAddStory::AddStory).to receive(:find).and_return(add_story_double)
#         allow(add_story_double).to receive(:update).and_return(false)
#       end

#       it 'returns a JSON message indicating the story was not updated' do
#         put :update, params: { id: add_story.id, "data": { "attributes": { "text": "", "mention": "@evans", "account_id": account.id }}}
#         expect(JSON.parse(response.body)).to eq({ 'message' => 'Story not updated' })
#       end
#     end
#   end

#   describe "#destroy" do
#     it "destroys all stories and returns success message" do
#       delete :destroy, params: { id: add_story.id }
#       expect(response).to have_http_status(200)
#     end
#   end
# end
