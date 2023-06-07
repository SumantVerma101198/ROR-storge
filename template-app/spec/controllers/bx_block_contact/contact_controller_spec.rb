require 'rails_helper'
RSpec.describe BxBlockContact::ContactController, type: :controller do

  let(:feedback) { FactoryBot.create(:contact) }

  describe "#index" do
    it "show all feedbacks" do
      get :index
      expect(response).to have_http_status :ok
    end
  end

  describe '#create' do
    it 'will create feedback' do
      params = {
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
  end

  describe "#show" do
    it 'will show a particular feedback' do
      get :show, params: { id: feedback.id}
      expect(response).to have_http_status(200)
    end
  end

  describe "#destroy" do
    it "destroys all suppliers and returns success message" do
      delete :destroy, params: { id: feedback.id }
      expect(response).to have_http_status(200)
    end
  end

  describe "#update " do
    it 'will update a request' do
      put :update, params: { id: feedback.id, "data": { "attributes": {"email": "liam@gmail.com" }}}
      expect(response).to have_http_status(200)
    end
  end
end
