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

    describe "destroy" do
      it "delete request" do
        delete :destroy, params: { id: account.id }
        expect(response).to have_http_status(302)
      end
    end

    describe "destroy multiple" do
      # let!(:selected_accounts) { [account.id, account1.id] }
      it "delete request" do
        post :batch_action, params: {  collection_selection: ["#{account.id}"],
            confirm: "Are you sure you want to delete these accounts?",
            batch_action: "destroy"  }
        expect(response).to have_http_status(302)
      end
    end


     # let!(:selected_accounts) { [account.id, account1.id] }

  end

end
