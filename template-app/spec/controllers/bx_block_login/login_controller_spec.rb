require 'rails_helper'

RSpec.describe BxBlockLogin::LoginsController, type: :controller do

  describe '#create' do
    context 'login account' do
      let(:email_account) { FactoryBot.create(:email_account) }
      it 'account is successful login' do
        params = {
          data: {
            type: 'email_account',
            attributes: {
              email: email_account.email,
              password: email_account.password,
              terms_and_condition: true
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status :ok
      end
    end
  end
end
