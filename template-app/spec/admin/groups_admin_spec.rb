require 'rails_helper'
require 'spec_helper'
include Warden::Test::Helpers
RSpec.describe Admin::GroupsController, type: :controller do
  render_views
  let(:admin) { AdminUser.create(email: 'admin@example.com', password: 'password') }

  before(:each) do
    sign_in admin
    @group = FactoryBot.create(:groups)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index, params: { id: @group.id }
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET #show' do
    let(:group) { FactoryBot.create(:groups) }
    it 'returns a successful response' do
      get :show, params: { id: group.id }
      expect(response).to be_successful
    end
  end
end
