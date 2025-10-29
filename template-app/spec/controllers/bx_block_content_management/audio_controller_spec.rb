require 'rails_helper'

RSpec.describe BxBlockContentManagement::AudioController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @audio = FactoryBot.create(:audio)
    @folder = FactoryBot.create(:folders)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end
    
    it 'creates an audio document' do
      request.headers.merge!({ token: @token })
      post :create, format: :json, params:{title: "abcde", labels: "audio pic"}
      expect(response).to have_http_status(:created)
    end

    it 'updates audio document' do
      request.headers.merge!({ token: @token })
      patch :update, format: :json, params:{title: "abcde", labels: "audio pic", id: @audio.id}
      expect(response).to have_http_status(:ok)
    end

    it 'searches the audio' do
      request.headers.merge!({ token: @token })
      get :search, format: :json, params:{labels: "audio"}
      expect(response).to have_http_status(:success)
    end

     it 'shows the image' do
      request.headers.merge!({ token: @token })
      get :show, format: :json, params:{id: @audio.id}
      expect(response).to have_http_status(:success)
    end

    it 'moves audio document' do
      request.headers.merge!({ token: @token })
      patch :move, format: :json, params:{new_folder_id: @folder.id, id: @audio.id}
      expect(response).to have_http_status(:ok)
    end

    it 'does not shows the image' do
      request.headers.merge!({ token: @token })
      get :show, format: :json, params:{id: 0}
      expect(response).to have_http_status(:not_found)
    end

     it 'deletes the audio' do
      request.headers.merge!({ token: @token })
      delete :destroy, format: :json, params:{id: @audio.id}
      expect(response).to have_http_status(:success)
    end

    it 'do not deletes the audio' do
      request.headers.merge!({ token: @token })
      delete :destroy, format: :json, params:{id: 0}
      expect(response).to have_http_status(:not_found)
    end

  end
end