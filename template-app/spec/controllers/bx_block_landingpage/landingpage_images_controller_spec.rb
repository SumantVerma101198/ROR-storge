require 'rails_helper'

RSpec.describe BxBlockLandingpage::LandingpageImagesController, type: :controller do
  before do
    account = FactoryBot.create(:accounts)
    tokens = BuilderJsonWebToken.encode(account.id)
    request.headers[:token] = tokens
  end
  describe 'GET #index' do
    it 'returns a list of landingpage images' do
      get :index
      expect(response).to have_http_status(:success)
    end
  end
  describe 'POST #create' do
    let(:valid_image) { fixture_file_upload('image1.png', 'image/png') }

    context 'with valid parameters' do
      it 'creates a new landingpage image' do
        post :create, params: { image: valid_image }
        expect(response).to have_http_status(:success)
      end
    end
  end
end
