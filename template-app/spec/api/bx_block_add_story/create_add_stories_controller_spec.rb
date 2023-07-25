require 'rails_helper'
RSpec.describe BxBlockAddStory::CreateAddStoriesController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
  end

  let(:create_add_story) { FactoryBot.create(:create_add_story, account_id: @user.id) }
  let(:insert_location) { FactoryBot.create(:insert_location) }

  describe '#index' do
    context 'when stories are present' do
      let!(:stories) { create_list(:create_add_story, 3, account_id: @user.id) }

      it 'renders all stories' do
        get :index, params: { token: @token }
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when stories are not present' do
      let!(:stories) { create_list(:create_add_story, 3) }

      it 'not renders all stories' do
        get :index, params: { token: @token }
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#create' do
    context "valid params for create" do
      it 'will create stories' do
        params = {
          token: @token,
          data: {
            attributes: {
              text: "Hello",
              tags: "@wayne",
              account_id: @user.id,
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(201)
      end
    end
  end

  describe "#show" do
    it 'will show a particular story' do
      get :show, params: { token: @token, id: create_add_story.id }
      expect(response).to have_http_status(200)
    end

    it 'will not show a particular story' do
      get :show, params: { token: @token , id: 0 }
      expect(response).to have_http_status(404)
    end
  end

  describe "#update " do
    it 'will update a story' do
      put :update, params: { token: @token, id: create_add_story.id, "data": { "attributes": { "text": "New data", "tags": "@evans", "account_id": @user.id } } }
      expect(response).to have_http_status(200)
    end
  end

  describe "#destroy" do
    it "destroys all stories and returns success message" do
      delete :destroy, params: { token: @token , id: create_add_story.id }
      expect(response).to have_http_status(200)
    end

    it "destroys all stories and returns success message" do
      delete :destroy, params: { token: @token , id: 0 }
      expect(response).to have_http_status(404)
    end
  end
end
