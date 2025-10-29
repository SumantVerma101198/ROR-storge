require 'rails_helper'

describe BxBlockContentflag::ContentflagController, :type => :controller do 

	 before(:all) do 
      @account = FactoryBot.create(:account)
      @token = BuilderJsonWebToken.encode(@account.id)
      @post = FactoryBot.create(:post)
      @report = FactoryBot.create(:report)
     end

     describe '/bx_block_contentflag/deactivate' do
  	it 'should able to deactivate account' do
  	  request.headers.merge! ({ token: @token })
      patch :delete, format: :json, params:{id: @account.id, choice: "user"}
      expect(response).to have_http_status(:ok)
    end

    it 'should able to delete post' do
  	  request.headers.merge! ({ token: @token })
      patch :delete, format: :json, params:{id: @post.id, choice: "post"}
      expect(response).to have_http_status(:ok)
    end

    it 'should able to list reports' do
  	  request.headers.merge! ({ token: @token })
      get :index
      expect(response).to have_http_status(:ok)
    end
  end

 end