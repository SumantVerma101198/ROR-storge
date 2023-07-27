require 'rails_helper'

describe BxBlockSettings::SettingsController, :type => :controller do 

	 before(:all) do 
      @account = FactoryBot.create(:account)
      @token = BuilderJsonWebToken.encode(@account.id)
     end
    

    describe '#index' do
    it 'should be able to return user details' do
      request.headers.merge! ({ token: @token })
      get :index
      expect(response).to have_http_status(:ok)
    end
  end
  
    describe '/bx_block_settings/password' do
  	it 'should able to change password' do
  	  request.headers.merge! ({ token: @token })
      patch :password, format: :json, params:{ current_password: 'Ram@123', new_password: 'password1', confirm_password: 'password1'}
      expect(response).to have_http_status(:ok)
    end
  end

  describe '/bx_block_settings/deactivate' do
  	it 'should able to deactivate account' do
  	  request.headers.merge! ({ token: @token })
      patch :deactivate
      expect(response).to have_http_status(:ok)
    end
  end

  describe '/bx_block_settings/u' do
  	it 'should able to deactivate account' do
  	  request.headers.merge! ({ token: @token })
      patch :update_profile, format: :json, params:{first_name: "abcde"}
      expect(response).to have_http_status(:ok)
    end
  end

  describe '/bx_block_settings/show_profile' do
    it 'should be able to return user details' do
      request.headers.merge! ({ token: @token })
      get :show_profile
      expect(response).to have_http_status(:ok)
    end
  end
end