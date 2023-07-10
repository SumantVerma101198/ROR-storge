require 'rails_helper'

describe BxBlockSettings::InvitationController, :type => :controller do 

	 before(:all) do 
      @account = FactoryBot.create(:account)
      @token = BuilderJsonWebToken.encode(@account.id)
      @event = FactoryBot.create(:event)
      @invitation = FactoryBot.create(:invitation, account_id: @account.id, event_id: @event.id)
     end

     describe '/bx_block_settings/pending_events' do
    	it 'should able to get invited events' do
    		request.headers.merge! ({ token: @token })
    		get :pending_events, format: :json
    		expect(response).to have_http_status(:ok)
    	end
    end

    describe '/bx_block_settings/my_events' do
    	it 'should able get my events' do
    		request.headers.merge! ({ token: @token })
    		get :my_events, format: :json
    		expect(response).to have_http_status(:not_found)
    	end
    end

    describe '/bx_block_settings/accept_invite' do
    	it 'should able to accept  invite' do
    		request.headers.merge! ({ token: @token })
    		invite = FactoryBot.create(:invitation, status:0)
    		patch :accept_invite, format: :json, params:{id: invite.id}
    		expect(response).to have_http_status(:ok)
    	end
    end

    describe '/bx_block_settings/reject_invite' do
    	it 'should able to reject invite ' do
    		request.headers.merge! ({ token: @token })
    		invite = FactoryBot.create(:invitation, status:0)
    		patch :reject_invite, format: :json, params:{id: invite.id}
    		expect(response).to have_http_status(:ok)
    	end
    end

    describe '/bx_block_settings/attending' do
    	it 'should able to attend a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		post :attending, format: :json, params:{id: event.id, invited_account_ids: @account.id}
    		expect(response).to have_http_status(:ok)
    	end
    end

    describe '/bx_block_settings/invite' do
    	it 'should able to invite a event' do
    		request.headers.merge! ({ token: @token })
    		event = FactoryBot.create(:event)
    		post :invite, format: :json, params:{id: event.id, invited_account_ids: @account.id}
    		expect(response).to have_http_status(:ok)
    	end
    end
 end