require 'rails_helper'

RSpec.describe BxBlockContentManagement::ImageController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @image = FactoryBot.create(:image)
    @folder = FactoryBot.create(:folders)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end
    
    it 'creates image document' do
      request.headers.merge!({ token: @token })
      post :create, format: :json, params:{title: "abcde", labels: "image pic"}
      expect(response).to have_http_status(:created)
    end

    it 'searches the image' do
      request.headers.merge!({ token: @token })
      get :search, format: :json, params:{labels: "image"}
      expect(response).to have_http_status(:success)
    end

     it 'shows the image' do
      request.headers.merge!({ token: @token })
      get :show, format: :json, params:{id: @image.id}
      expect(response).to have_http_status(:success)
    end

    it 'updates image document' do
      request.headers.merge!({ token: @token })
      patch :update, format: :json, params:{title: "abcde", labels: "audio pic", id: @image.id}
      expect(response).to have_http_status(:ok)
    end

    it 'moves image document' do
      request.headers.merge!({ token: @token })
      patch :move, format: :json, params:{new_folder_id: @folder.id, id: @image.id}
      expect(response).to have_http_status(:ok)
    end

    it 'does not shows the image' do
      request.headers.merge!({ token: @token })
      get :show, format: :json, params:{id: 0}
      expect(response).to have_http_status(:not_found)
    end

     it 'deletes the image' do
      request.headers.merge!({ token: @token })
      delete :destroy, format: :json, params:{id: @image.id}
      expect(response).to have_http_status(:success)
    end

    it 'do not deletes the image' do
      request.headers.merge!({ token: @token })
      delete :destroy, format: :json, params:{id: 0}
      expect(response).to have_http_status(:not_found)
    end

  end
end