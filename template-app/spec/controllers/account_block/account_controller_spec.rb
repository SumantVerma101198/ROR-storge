require 'rails_helper'
require 'helpers/account_helper'

RSpec.describe AccountBlock::AccountsController, type: :controller do

  describe "#index" do
    it 'will return list of purchase orders' do
      account = AccountBlock::EmailAccount.create(email: Faker::Internet.email, password: "123456", terms_and_condition: true)
      get :index
      expect(response).to have_http_status(200)
    end

    it 'will not return list of purchase orders' do
      account = AccountBlock::EmailAccount.create(email: Faker::Internet.email, password: "123456")
      get :index
      expect(response).to have_http_status(200)
    end
  end

  describe '#create' do
    context 'email account' do
      it 'creates email account successfully' do
        params = {
          data: {
            type: 'email_account',
            attributes: {
              user_name: 'johndoe12',
              email: Faker::Internet.email,
              password: '123456',
              activated: true,
              terms_and_condition: true
            }
          }
        }

        post :create, params: params
        expect(response).to have_http_status(:created)
      end
    end

    context 'email exist' do
      let(:account) { FactoryBot.create(:email_account) }
      it 'when email is already taken' do
        params = { data: { attributes: { user_name: "test", email: account.email }}}
        post :create, params: params
        expect(response).to have_http_status :unprocessable_entity
      end
    end

      context 'phone number exist' do
        let(:account) { FactoryBot.create(:email_account) }
        it 'when phone number is already taken' do
          params = { data: { attributes: { email: Faker::Internet.email, full_phone_number: account.full_phone_number, password:"Xyz123!abc" }}}
          post :create, params: params
          expect(response).to have_http_status :unprocessable_entity
        end
      end
   end

  describe "#search" do
    let(:account) { FactoryBot.create(:email_account, activated: true) }
    let(:token) { BuilderJsonWebToken.encode(account.id) }
    it 'will return all search user list' do
      @token = BuilderJsonWebToken.encode(account.id)
      get :search, params: { query: { first_name: account.first_name }, token: @token}
      expect(response).to have_http_status :ok
    end
  end
end



