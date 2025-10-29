require 'rails_helper'
include Warden::Test::Helpers
RSpec.describe Admin::LandingpageImagesController, type: :controller do
  render_views
  let(:admin) { AdminUser.create(email: 'admin@example.com', password: 'password') }

  before(:each) do
    sign_in admin
    @image = FactoryBot.create(:landingpage_images)
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index, params: { id: @image.id }
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET #show' do
    let(:image) { FactoryBot.create(:landingpage_images) }
    it 'returns a successful response' do
      get :show, params: { id: image.id }
      expect(response).to be_successful
    end
  end
end
