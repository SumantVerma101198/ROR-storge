require 'rails_helper'

RSpec.describe BxBlockFriendlist::FriendRequestsController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @account2 = FactoryBot.create(:accounts)
    @account3 = FactoryBot.create(:accounts)
    @account4 = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @token2 = BuilderJsonWebToken.encode(@account2.id)
    @token3 = BuilderJsonWebToken.encode(@account3.id)
    @token4 = BuilderJsonWebToken.encode(@account4.id)

    @request2 = FactoryBot.create(:friend_requests, sender_id: @account.id, receiver_id: @account2.id, status: 0)
  end

  # let(:current_account) { create(:account) } # Assuming you have an Account factory set up

  describe 'GET #index' do
    it 'returns incoming and outgoing  friend requests' do
      request.headers.merge!({ token: @token })
      post :create, format: :json, params: { friend_request: { receiver_id: @account2.id } }
      get :index, format: :json
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'creating a follow request' do
    it 'should create a request.' do
      request.headers.merge!({ token: @token3 })
      receiver_id = @account4.id
      post :create, format: :json, params: { receiver_id: receiver_id }
      expect(JSON.parse(response.body)['message']).to eq('Friend request sent.')
      expect(response).to have_http_status(:ok)
    end
    it 'should not create a request.' do
      request.headers.merge!({ token: @token })
      post :create, format: :json, params: { receiver_id: 100_000 }
      expect(response).to have_http_status(422)
    end

    it 'returns an error message when trying to follow oneself' do
      request.headers.merge!({ token: @token })
      post :create, params: { receiver_id: @account.id }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors']).to include('message' => 'You cannot follow yourself.')
    end
    it 'returns an error message when a request has already been sent' do
      request.headers.merge!({ token: @token })
      post :create, params: { receiver_id: @account2.id, status: 1 }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors']).to include('message' => 'You already requested.')
    end
  end

  describe 'PATCH #update' do
    context 'with valid parameters' do
      it 'accepts the friend request and creates a friendship' do
        request.headers.merge!({ token: @token })
        account_id = @request2.sender_id
        friend_id = @request2.receiver_id
        patch :update, params: { id: @request2.id, friend_request: { status: 1 } }
        # post :create, params: {friendships: { account_id: account_id , friend_id: friend_id}}
        expect(response).to have_http_status(:success)
      end

      it 'declines the friend request and destroys it' do
        request.headers.merge!({ token: @token })
        patch :update, params: { id: @request2.id, friend_request: { status: 2 } }
        expect do
          delete :destroy, params: { id: @request2.id }
        end.to change(BxBlockFriendlist::FriendRequest, :count).by(0)
        expect { @request2.reload }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
    context 'with invalid parameters' do
      it 'returns an error when the request is not found' do
        request.headers.merge!({ token: @token })
        patch :update, params: { id: 999, friend_request: { status: 1 } }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']).to include('Record not found')
      end

      it 'returns an error when the request has already been accepted' do
        request.headers.merge!({ token: @token })
        @request2.update(status: 1)
        patch :update, params: { id: @request2.id, friend_request: { status: 1 } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the friend request' do
      request.headers.merge!({ token: @token })
      expect do
        delete :destroy, params: { id: @request2.id }
      end.to change(BxBlockFriendlist::FriendRequest, :count).by(-1)
      expect(response).to have_http_status(:success)
      expect(JSON.parse(response.body)['message']).to eq('Friend request declined.')
    end

    it 'returns an error when failing to decline the friend request' do
      request.headers.merge!({ token: @token })
      allow_any_instance_of(BxBlockFriendlist::FriendRequest).to receive(:destroy).and_return(false)

      delete :destroy, params: { id: @request2.id }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['error']).to eq('Failed to decline friend request.')
    end
  end
end
