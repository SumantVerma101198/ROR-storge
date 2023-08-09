require 'rails_helper'

describe BxBlockNotifications::NotificationsController, :type => :controller do 

  before(:all) do 
    @account = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@account.id)
    @notification = FactoryBot.create(:notification)
  end

  describe '/bx_block_notifications/notification' do
    it 'should list notifications' do
        request.headers.merge! ({ token: @token })
      get :index, format: :json
      expect(response).to have_http_status(:ok)
    end
    
     it 'should return profiles' do
      request.headers.merge! ({ token: @token })
      get :show, format: :json, params:{id: @notification.id}
      expect(response).to have_http_status(:ok)
    end

    it 'should destroy notification' do
      request.headers.merge! ({ token: @token })
      delete :destroy, format: :json, params:{id: @notification.id}
      expect(response).to have_http_status(:ok)
    end

end
end