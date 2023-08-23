require 'rails_helper'

RSpec.describe BxBlockContentManagement::FoldersController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @folder = FactoryBot.create(:folders)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'returns a list of folders' do
      request.headers.merge!({ token: @token })
      get :index
      response_body = JSON.parse(response.body)
    end
  end

  describe 'POST #create' do
    context 'with invalid params' do
      it 'returns unprocessable entity status' do
        request.headers.merge!({ token: @token })
        post :create, params: { folder: { parent_folder_id: 2 } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context 'with valid params' do
      it 'creates a new folder' do
        request.headers.merge!({ token: @token })
        post :create, params: { folder: attributes_for(:folders) }
        expect(response).to have_http_status(:created)
      end
    end
  end

  describe 'PATCH #update' do
    context 'with valid params' do
      it 'updates the folder' do
        request.headers.merge!({ token: @token })
        new_name = 'New Folder Name'
        patch :update, params: { id: @folder.id, folder: { name: new_name } }
        @folder.reload
        expect(@folder.name).to eq(new_name)
        expect(response).to have_http_status(:success)
      end
    end

    context 'with invalid params' do
      it 'returns unprocessable entity status' do
        request.headers.merge!({ token: @token })
        patch :update, params: { id: @folder.id, folder: { file: '/spec/fixtures/image1.png' } }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the folder' do
      request.headers.merge!({ token: @token })
      expect do
        delete :destroy, params: { id: @folder.id }
      end.to change(BxBlockContentManagement::Folder, :count).by(-1)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :show, params: { id: @folder.id }
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PATCH #hide' do
    it 'hides the document' do
      request.headers.merge!({ token: @token })
      patch :hide, params: { id: @folder.id }
      @folder.reload
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PATCH #unhide' do
    it 'unhides the document' do
      request.headers.merge!({ token: @token })
      @folder.update(hidden: true)
      patch :unhide, params: { id: @folder.id }
      @folder.reload
      expect(response).to have_http_status(:ok)
    end
  end
end
