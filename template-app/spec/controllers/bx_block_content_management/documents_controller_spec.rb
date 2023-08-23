require 'rails_helper'

RSpec.describe BxBlockContentManagement::DocumentsController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @document = FactoryBot.create(:documents)
    @document1 = FactoryBot.create(:documents)
    @document2 = FactoryBot.create(:documents)
    @folder = FactoryBot.create(:folders)
    @folder1 = FactoryBot.create(:folders)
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
        post :create, params: { document: { title: 'title', description: 'description', folder_id: @folder.id, tag_list: 'tag1 tag2'} }
        expect(response).to have_http_status(:created)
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

  describe 'GET #show' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :show, params: { id: @document.id }
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PATCH #hide' do
    it 'hides the document' do
      request.headers.merge!({ token: @token })
      patch :hide, params: { id: @document.id }
      @document.reload
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PATCH #unhide' do
    it 'unhides the document' do
      request.headers.merge!({ token: @token })
      @document.update(hidden: true)
      patch :unhide, params: { id: @document.id }
      @document.reload
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET #list_of_folder_and_document' do
    it 'returns a list of folders and documents' do
      request.headers.merge!({ token: @token })
      get :list_of_folder_and_document
      expect(response).to have_http_status(:ok)
    end

    it 'returns a sorted list based on creation date' do
      request.headers.merge!({ token: @token })
      get :list_of_folder_and_document, params: { sort_by: 'oldest' }
      expect(response).to have_http_status(:ok)
    end

    it 'returns a sorted list based on title' do
      request.headers.merge!({ token: @token })
      get :list_of_folder_and_document, params: { sort_by: 'az' }
      expect(response).to have_http_status(:ok)
    end

    it 'returns a sorted list based on title' do
      request.headers.merge!({ token: @token })
      get :list_of_folder_and_document, params: { sort_by: 'folders' }
      expect(response).to have_http_status(:ok)
    end
  end

  # describe 'GET #sort_by_folder' do
  #   it 'returns a list of folders and documents sorted by folders first' do
  #     request.headers.merge!({ token: @token })
  #     get :sort_by_folder
  #     expect(response).to have_http_status(:ok)
  #     json_response = JSON.parse(response.body)
  #   end
  # end

  describe 'GET #search' do
    it 'returns a list of matching documents for valid tags' do
      request.headers.merge!({ token: @token })
      tag = 'important'
      @document.tag_list.add(tag)
      @document.save
      get :search, params: { q: tag }
      expect(response).to have_http_status(:ok)
    end

    it 'returns an error message for an empty search query' do
      request.headers.merge!({ token: @token })
      get :search
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
  
  describe 'GET #recent_tag_searches' do
    it 'returns recent searched records' do
      request.headers.merge!({ token: @token })
      search_queries = [
        ['work', 'life'],
        ['work']
      ]
      search_queries.each do |query|
        BxBlockContentManagement::SearchHistory.create(search_query: query, searched_at: Time.now)
      end
      get :recent_tag_searches
      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response['message']).to eq('recent searched records')
    end
  end

  describe 'POST #share_document' do
    it 'shares the document with a valid account' do
      request.headers.merge!({ token: @token })
      post :share_document, params: { id: @document.id, account_id: @account.id }
      expect(response).to have_http_status(:ok)
    end

    it 'returns an error for an invalid document or account' do
      request.headers.merge!({ token: @token })
      post :share_document, params: { id: 999, account_id: 999 }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
