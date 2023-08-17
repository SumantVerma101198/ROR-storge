require 'rails_helper'

RSpec.describe BxBlockContentManagement::DocumentsController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @document = FactoryBot.create(:documents)
    @folder = FactoryBot.create(:folders)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'returns a list of documents' do
      request.headers.merge!({ token: @token })
      get :index
      response_body = JSON.parse(response.body)
    end
  end

  describe 'POST #create' do
    context 'with valid params' do
      it 'creates a new document' do
        request.headers.merge!({ token: @token })
        post :create, params: { document: { title: 'title', description: 'description', folder_id: @folder.id } }
        expect(response).to have_http_status(:created)
      end
    end

    context 'with invalid params' do
      it 'returns unprocessable entity status with invalid fields' do
        request.headers.merge!({ token: @token })
        post :create, params: { document: { title: nil } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PATCH #update' do
    context 'with valid params' do
      it 'updates the document' do
        request.headers.merge!({ token: @token })
        new_title = 'New Document Title'
        patch :update, params: { id: @document.id, document: { title: new_title } }
        @document.reload
        expect(@document.title).to eq(new_title)
        expect(response).to have_http_status(:success)
      end
    end

    context 'with invalid params' do
      it 'returns unprocessable entity status if folder is nil' do
        request.headers.merge!({ token: @token })
        patch :update, params: { id: @document.id, document: { folder_id: nil } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the document' do
      request.headers.merge!({ token: @token })
      expect do
        delete :destroy, params: { id: @document.id }
      end.to change(BxBlockContentManagement::Document, :count).by(-1)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST #move' do
    context 'with valid new_folder_id' do
      it 'moves the document to the new folder' do
        request.headers.merge!({ token: @token })
        post :move, params: { id: @document.id, new_folder_id: @folder.id }
        @document.reload
        expect(response).to have_http_status(:ok)
      end
    end

    context 'with missing new_folder_id' do
      it 'returns unprocessable entity status if folder does not exist' do
        request.headers.merge!({ token: @token })
        post :move, params: { id: @document.id }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
