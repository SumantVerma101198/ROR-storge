require 'rails_helper'
require 'spec_helper'
include Warden::Test::Helpers
RSpec.describe Admin::BlockUsersController, type: :controller do
  render_views
  let(:admin) { AdminUser.create(email: 'admin@example.com', password: 'password') }

  before(:each) do
    sign_in admin
    @block = FactoryBot.create(:blocked_users)
    @account1 = FactoryBot.create(:accounts)
    @account2 = FactoryBot.create(:accounts)
  end

  describe 'GET #index' do
    it 'returns a successful response ' do
      get :index, params: { id: @block.id }
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET #show' do
    let(:block_user) { FactoryBot.create(:blocked_users) }
    it 'returns a successful response ' do
      get :show, params: { id: block_user.id }
      expect(response).to be_successful
    end
  end

  # describe 'POST #create' do
  #   it 'creates a new blocked user' do
  #     post :create, params: { block_user: { account_id: @account1.id, blocked_account_id: @account2.id } }
  #     expect(response.status).to eq(200)
  #   end
  # end
end
