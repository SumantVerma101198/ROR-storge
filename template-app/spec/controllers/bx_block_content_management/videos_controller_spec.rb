require 'rails_helper'

RSpec.describe BxBlockContentManagement::VideosController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @video = FactoryBot.create(:videos)
    @video1 = FactoryBot.create(:videos)
    @video2 = FactoryBot.create(:videos)
    @folder = FactoryBot.create(:folders)
    @folder1 = FactoryBot.create(:folders)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'returns a list of videos' do
      request.headers.merge!({ token: @token })
      get :index
      response_body = JSON.parse(response.body)
    end
  end

  describe 'POST #create' do
    context 'with valid params' do
      it 'creates a new video' do
        request.headers.merge!({ token: @token })
        post :create,
             params: { video: { title: 'title', description: 'description', folder_id: @folder.id,
                                tag_list: 'tag1 tag2' } }
        expect(response).to have_http_status(:created)
      end
    end
  end

  describe 'PATCH #update' do
    context 'with valid params' do
      it 'updates the video' do
        request.headers.merge!({ token: @token })
        new_title = 'New Video Title'
        patch :update, params: { id: @video.id, video: { title: new_title } }
        @video.reload
        expect(@video.title).to eq(new_title)
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the video' do
      request.headers.merge!({ token: @token })
      expect do
        delete :destroy, params: { id: @video.id }
      end.to change(BxBlockContentManagement::Video, :count).by(-1)
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST #move' do
    context 'with valid new_folder_id' do
      it 'moves the video to the new folder' do
        request.headers.merge!({ token: @token })
        post :move, params: { id: @video.id, new_folder_id: @folder.id }
        @video.reload
        expect(response).to have_http_status(:ok)
      end
    end

    context 'with missing new_folder_id' do
      it 'returns unprocessable entity status if folder does not exist' do
        request.headers.merge!({ token: @token })
        post :move, params: { id: @video.id }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      request.headers.merge!({ token: @token })
      get :show, params: { id: @video.id }
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET #list_of_folder_and_video' do
    it 'returns a list of folders and videos' do
      request.headers.merge!({ token: @token })
      get :list_of_folder_and_video
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET #search' do
    it 'returns a list of matching videos for valid tags' do
      request.headers.merge!({ token: @token })
      tag = 'important'
      @video.tag_list.add(tag)
      @video.save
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
        %w[work life],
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

  describe 'POST #share_video' do
    it 'shares the video with a valid account' do
      request.headers.merge!({ token: @token })
      post :share_video, params: { id: @video.id, account_id: @account.id }
      expect(response).to have_http_status(:ok)
    end

    it 'returns an error for an invalid video or account' do
      request.headers.merge!({ token: @token })
      post :share_video, params: { id: 999, account_id: 999 }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
