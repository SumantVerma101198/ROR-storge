require 'rails_helper'
RSpec.describe BxBlockContact::ContactController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
  end

  let(:feedback) { FactoryBot.create(:contact, account: @user) }

  describe "#index" do
    it "show all feedbacks" do
      get :index
      expect(response).to have_http_status :ok
    end
  end

  describe '#create' do
    it 'will create feedback' do
      params = {
        token: @token,
        data: {
          attributes: {
            full_name: "John Doe",
            email: "john@gmail.com",
            contact_number: "+91132456",
            subject: "chat issue",
            details: "Chatting issue."
          }
        }
      }
      post :create, params: params
      expect(response).to have_http_status(201)
    end

    it 'will not create feedback' do
      params = {
        token: @token,
        data: {
          attributes: {
            full_name: "John Doe",
            email: "john@gmail.com",
            contact_number: "+12345678910122",
            subject: "chat issue",
            details: "Chatting issue."
          }
        }
      }
      post :create, params: params
      expect(response).to have_http_status(422)
    end
  end

  describe "#show" do
    context 'show feedback' do
      let!(:feedback) { FactoryBot.create(:contact, account: @user) }
      it 'will show a particular feedback' do
        get :show, params: { id: feedback.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'not show feedback' do
      it 'will not show a particular feedback' do
        get :show, params: { id: -1 }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#destroy" do
    it "destroys all suppliers and returns success message" do
      delete :destroy, params: { token: @token, id: feedback.id }
      expect(response).to have_http_status(200)
    end
  end

  describe "#update " do
    it 'will update a request' do
      put :update, params: { token: @token, id: feedback.id, "data": { "attributes": {"email": "liam@gmail.com" }}}
      expect(response).to have_http_status(200)
    end
  end
end
