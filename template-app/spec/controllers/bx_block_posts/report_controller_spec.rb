require 'rails_helper'

RSpec.describe BxBlockPosts::ReportController, type: :controller do

  before(:all) do 
    @account = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@account.id)
    @post = FactoryBot.create(:post)
    # @comment = FactoryBot.create(:comment)
  end

  describe '/bx_block_posts/report/:id' do
    it 'should report post' do
        request.headers.merge! ({ token: @token })
      post :create, format: :json, params: { reason: "offensive", post_id: @post.id }
      expect(response).to have_http_status(:ok)
    end

    it 'should remove reported post' do
        request.headers.merge! ({ token: @token })
      delete :destroy, format: :json, params: { id: @post.id }
      expect(response).to have_http_status(:ok)
    end
end

    describe '/bx_block_posts/report_post' do
    it 'should list repoprted posts' do
        request.headers.merge! ({ token: @token })
      get :report_post, format: :json, params: { id: @post.id }
      expect(response).to have_http_status(:ok)
    end
 end
end