require 'rails_helper'

RSpec.describe BxBlockFriendlist::BlockUsersController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @account2 = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @blocked_user = FactoryBot.create(:blocked_users)
  end

  describe 'GET #index' do
    it 'returns a list of blocked users' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST #create' do
    context 'when user is already blocked' do
      before do
        FactoryBot.create(:blocked_users, account: @account, blocked_account: @account2)
        request.headers.merge!({ token: @token })
        post :create, params: { blocked_account_id: @account2.id }
      end

      it 'returns an error message' do
        request.headers.merge!({ token: @token })
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context 'when user is not blocked' do
      it 'creates a new blocked user' do
        request.headers.merge!({ token: @token })
        post :create, params: { blocked_account_id: @account2.id }
        expect(response).to have_http_status(:success)
      end

      it 'failed to creates a new blocked user' do
        request.headers.merge!({ token: @token })
        post :create, params: { blocked_account_id: 1000 }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'unblocks the user' do
      request.headers.merge!({ token: @token })
      FactoryBot.create(:blocked_users, account: @account, blocked_account: @account2)
      delete :destroy, params: { id: @account2.id }
      expect(response).to have_http_status(:success)
    end

    it 'returns an error message when user is nil' do
      request.headers.merge!({ token: @token })
      delete :destroy, params: { id: 123 }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
