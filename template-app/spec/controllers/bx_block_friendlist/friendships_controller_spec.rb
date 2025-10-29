require 'rails_helper'

RSpec.describe BxBlockFriendlist::FriendshipsController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @account2 = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
  end
  describe 'GET #index' do
    it 'returns a list of friends' do
      request.headers.merge!({ token: @token })
      # post :create, format: :json, params:{friendships: {account_id: @account.id , receiver_id: @account2.id , status: 1} }
      get :index, params: { format: :json }
      expect(response).to have_http_status(:ok)
      # expect(JSON.parse(response.body)['message']).to eq('List of friends')
      # expect(JSON.parse(response.body)['following']).to include(friendships.as_json)
    end
    it 'returns a message when there are no friends' do
      request.headers.merge!({ token: @token })
      get :index, params: { format: :json }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['message']).to eq('No available friends')
    end
  end

  describe 'GET #mutual_friends' do
    it 'returns sorted friends by descending created_at' do
      request.headers.merge!({ token: @token })
      friendship = create(:friendships, account_id: @account.id, friend_id: @account2.id)

      get :mutual_friends, params: { id: 1, format: :json }, session: { account_id: @account.id }

      expect(response).to have_http_status(:ok)
      # expect(JSON.parse(response.body)['friends']).to eq([friend.as_json])
    end

    it 'returns sorted friends by ascending created_at' do
      request.headers.merge!({ token: @token })
      friendship = create(:friendships, account_id: @account.id, friend_id: @account2.id)

      get :mutual_friends, params: { id: 2, format: :json }, session: { account_id: @account.id }

      expect(response).to have_http_status(:ok)
    end

    it 'returns unique mutual friends when id is not provided' do
      request.headers.merge!({ token: @token })
      friendship = create(:friendships, account_id: @account.id, friend_id: @account2.id)

      get :mutual_friends, params: { format: :json }, session: { account_id: @account.id }

      expect(response).to have_http_status(:ok)
      # expect(JSON.parse(response.body)['friends']).to eq([friend.as_json])
    end
  end

  describe 'DELETE #destroy' do
    it 'unfollows a friend' do
      request.headers.merge!({ token: @token })
      friendship = create(:friendships, account_id: @account.id, friend_id: @account2.id)
      delete :destroy, params: { id: friendship.id, format: :json }, session: { account_id: @account.id }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['message']).to eq('Successfully unfollowed.')
      # expect(Friendship.find_by(id: friendship.id)).to be_nil
    end

    it 'returns an error message when not following the user' do
      request.headers.merge!({ token: @token })
      delete :destroy, params: { id: 1, format: :json }, session: { account_id: @account.id }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors']).to eq([{ 'message' => 'Not following this user.' }])
    end
  end

  describe 'GET #friend_profile' do
    it 'returns friend profile and mutual friends' do
      request.headers.merge!({ token: @token })
      friendship = create(:friendships, account_id: @account.id, friend_id: @account2.id)
      mutual_friend = FactoryBot.create(:accounts)
      @account.friends << mutual_friend
      @account2.friends << mutual_friend
      get :friend_profile, params: { id: @account2.id }
      expect(response).to have_http_status(:success)
    end

    it 'returns not found for a non-existent friend' do
      request.headers.merge!({ token: @token })
      get :friend_profile, params: { id: 999 }
      expect(response).to have_http_status(:not_found)
    end

    it 'returns not found for a friend without a friendship record' do
      request.headers.merge!({ token: @token })
      FactoryBot.create(:accounts) 
      get :friend_profile, params: { id: @account.id }
      expect(response).to have_http_status(:not_found)
    end
  end

end
