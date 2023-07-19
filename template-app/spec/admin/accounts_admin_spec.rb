require 'rails_helper'
require 'spec_helper'

include Warden::Test::Helpers

RSpec.describe Admin::UsersController, type: :controller do
  render_views
  let(:admin) { AdminUser.create(email: 'admin@example.com', password: "password") }
 
  before(:each) do
    sign_in admin   
  end

  describe 'Admin::UsersController' do
    let!(:account) { create(:account) } 
    let!(:account1) { create(:account) }
    

    describe "get to index" do
      it "get request" do
        get :index, params: { id:  account.id }
        expect(response).to have_http_status(200)
      end
    end

    describe "show" do
      it "show request" do
        get :show,  params: {id:  account.id }
        expect(response).to have_http_status(200)
      end
    end

    describe "destroy " do
      it "delete request" do
        delete :destroy, params: { id: account.id }
        expect(response).to have_http_status(302)
      end
    end
  end

end