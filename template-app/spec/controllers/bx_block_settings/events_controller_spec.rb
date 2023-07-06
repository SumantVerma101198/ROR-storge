require 'rails_helper'

describe BxBlockSettings::EventController, :type => :controller do 

	 before(:all) do 
      @account = FactoryBot.create(:account)
      @token = BuilderJsonWebToken.encode(@account.id)
     end

    describe '/bx_block_settings/events' do
    	it 'should able to create a event' do
    		request.headers.merge! ({ token: @token })
    		post :create, format: :json, params: { name: "nice", invited_account_ids: @account.id, start_time: "09:30 AM"}
    		expect(response).to have_http_status(:created)
    	end
    end

    	
    describe '/bx_block_settings/events/:id' do
    	it 'should able to update a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		patch :update, format: :json, params: { name: "nice", invited_account_ids: @account.id, start_time: "09:30 AM", id: event.id}
    		expect(response).to have_http_status(:ok)
    	end

    	it 'should not be able to update a event' do
    		request.headers.merge! ({ token: @token })
    		# event = FactoryBot.create(:event)
    		patch :update, format: :json, params: { name: "nice", invited_account_ids: @account.id, start_time: "09:30 AM", id: 0}
    		expect(response).to have_http_status(:unprocessable_entity)
    	end

        it 'should able to delete a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		delete :destroy, format: :json, params: {id: event.id}
    		expect(response).to have_http_status(:ok)
    	end

    	it 'should not to be able delete a event' do
    		request.headers.merge! ({ token: @token })
    		delete :destroy, format: :json, params: {id: 0}
    		expect(response).to have_http_status(:unprocessable_entity)
    	end

    	it 'should able to show a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		get :show, format: :json, params: {id: event.id}
    		expect(response).to have_http_status(:ok)
    	end

    	it 'should not be able to show a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		get :show, format: :json, params: {id: 0}
    		expect(response).to have_http_status(:unprocessable_entity)
    	end

    end

     describe '/bx_block_settings/recomended_events' do
    	it 'should able to update a event' do
    		request.headers.merge! ({ token: @token })
    		# event = FactoryBot.create(:event)
    		get :recomended_events, format: :json
    		expect(response).to have_http_status(:ok)
    	end
    end
 end