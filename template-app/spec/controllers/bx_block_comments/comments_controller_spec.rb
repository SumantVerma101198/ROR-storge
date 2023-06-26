require 'rails_helper'

describe BxBlockComments::CommentsController, :type => :controller do 

  before(:all) do 
    @account = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@account.id)
    @post = FactoryBot.create(:post)
    @comment = FactoryBot.create(:comment)
  end


  describe '/bx_block_comments/comments/:id' do
    it 'should update comment' do
        request.headers.merge! ({ token: @token })
      patch :update, format: :json, params: { comment: "good", commentable_type: "BxBlockPosts::Post", id: @comment.id }
      expect(response).to have_http_status(:ok)
    end

it 'should not update comment' do
  request.headers.merge! ({ token: @token })
  patch :update, format: :json, params: { comment: "good", commentable_type: "BxBlockPosts::Post" }
  expect(response).to have_http_status(:unprocessable_entity)
end

    it 'should destroy comment' do
        request.headers.merge! ({ token: @token })
      delete :destroy, format: :json, params: {id: @comment.id}
      expect(response).to have_http_status(:ok)
    end

     it 'should show comment' do
        request.headers.merge! ({ token: @token })
      get :show, format: :json, params: {id: @comment.id}
      expect(response).to have_http_status(:ok)
    end

  end

  describe '/bx_block_comment/reply' do
    it 'should create reply comment' do
      request.headers.merge! ({ token: @token })
      post :reply, format: :json, params: { comment: "nice", commentable_type: "BxBlockPosts::Post", parent_id: @comment.id, commentable_id: @post.id }
      expect(response).to have_http_status(:created)
    end

it 'should not create reply comment' do
  request.headers.merge! ({ token: @token })
  post :reply, format: :json, params: { comment: "nice", commentable_type: "BxBlockPosts::Post", parent_id: 1}
  expect(response).to have_http_status(:unprocessable_entity)
end
  end

  describe '/bx_block_comments/replies' do
    it 'should display comment replies' do
      request.headers.merge! ({ token: @token })
      @comment.replies.create(comment: "hello",account_id: @account&.id, parent_id: @comment.id , commentable_id: @post&.id )
      get :replies, format: :json, params: { id: @comment.id}
      expect(response).to have_http_status(:ok)
    end

it 'should not display comment replies' do
  request.headers.merge! ({ token: @token })
  @comment.replies.create(comment: "hello",account_id: @account&.id , parent_id: @comment.id , commentable_id: @post&.id )
  get :replies, format: :json, params: { id: 0}
  expect(response).to have_http_status(:not_found)
end
  end

   describe '/bx_block_comments/comments' do

    it 'should able to create a comment' do
        request.headers.merge! ({ token: @token })
      post :create, format: :json, params: { comment: "nice", commentable_type: "BxBlockPosts::Post", commentable_id: @post.id}
      expect(response).to have_http_status(:created)
    end

      it 'should return comments' do
        request.headers.merge! ({ token: @token })
      get :display_comments, format: :json, params:{id: @post.id}
      expect(response).to have_http_status(:ok)
    end
   
    it 'should not create comment' do
      request.headers.merge! ({ token: @token })
      post :create, format: :json, params: {  commentable_type: "BxBlockPosts::Post", commentable_id: 10 }
      expect(response).to have_http_status(:unprocessable_entity)
    end
end
end