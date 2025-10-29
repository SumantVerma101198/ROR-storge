require 'rails_helper'

RSpec.describe BxBlockLandingpage::LandingpageContentsController, type: :controller do
  before do
    account = FactoryBot.create(:accounts)
    tokens = BuilderJsonWebToken.encode(account.id)
    request.headers[:token] = tokens
  end

  before(:each) do
    landingpage_content = FactoryBot.create(:landingpage_contents)
  end

  describe 'GET #index' do
    it 'returns a list of landing page contents' do
      get :index
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new landing page content' do
        post :create, params: { landingpage_content: { name: 'Page 1', content: 'Content 1' } }
        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['message']).to eq('Content stored successfully')
      end
    end
  end
end
