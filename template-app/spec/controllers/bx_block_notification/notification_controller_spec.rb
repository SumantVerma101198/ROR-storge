require 'rails_helper'

describe BxBlockNotifications::NotificationsController, :type => :controller do 

  before(:all) do 
    @account = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@account.id)
    # @post = FactoryBot.create(:post)
    # @comment = FactoryBot.create(:comment)
  end

  describe '/bx_block_notifications/notification' do
    it 'should list notifications' do
        request.headers.merge! ({ token: @token })
      get :index, format: :json
      expect(response).to have_http_status(:ok)
    end
end
end