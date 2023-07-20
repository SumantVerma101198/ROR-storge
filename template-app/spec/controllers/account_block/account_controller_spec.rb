require 'rails_helper'
require 'helpers/account_helper'

RSpec.describe AccountBlock::AccountsController, type: :controller do
  let(:account) { FactoryBot.create(:email_account) }
  let(:account) { FactoryBot.create(:email_account, activated: true) }

  describe '#index' do
    it 'will return list of purchase orders' do
      account = AccountBlock::EmailAccount.create(email: Faker::Internet.email, password: '123456',
                                                  terms_and_condition: true)
      get :index
      expect(response).to have_http_status(200)
    end

    it 'will not return list of purchase orders' do
      account = AccountBlock::EmailAccount.create(email: Faker::Internet.email, password: '123456')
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
              terms_and_condition: true,
              is_private: true
            }
          }
        }

        post :create, params: params
        expect(response).to have_http_status(:created)
      end
    end

    context 'email account for terms and conditions' do
      it 'when terms and condition is false' do
        params = {
          data: {
            type: 'email_account',
            attributes: {
              user_name: 'johndoe12',
              email: Faker::Internet.email,
              password: '123456',
              activated: true,
              terms_and_condition: false,
              is_private: true
            }
          }
        }

        post :create, params: params
        expect(response).to have_http_status(200)
      end
    end

    context 'email exist' do
      it 'when email is already taken' do
        params = { data: { attributes: { user_name: 'test', email: account.email } } }
        post :create, params: params
        expect(response).to have_http_status :unprocessable_entity
      end
    end

    context 'phone number exist' do
      it 'when phone number is already taken' do
        params = { data: { attributes: { email: Faker::Internet.email, full_phone_number: account.full_phone_number,
                                         password: 'Xyz123!abc' } } }
        post :create, params: params
        expect(response).to have_http_status :unprocessable_entity
      end
    end
  end

  describe '#search' do
    it 'will return all search user list' do
      get :search, params: { query: { first_name: account.first_name } }
      expect(response).to have_http_status :ok
    end

    it 'will return all search user list' do
      get :search, params: { query: { first_name: 123 } }
      expect(response).to have_http_status :ok
    end
  end

  describe '#logged_user ' do
    let(:account) { create(:account) }

    context 'when the user logged in ' do
      it 'returns the logged user  with status :ok' do
        allow(AccountBlock::Account).to receive(:find).and_return(account)
        get :logged_user, params: { id: account.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'when the user not logged in ' do
      it 'returns an error message with status :ok' do
        allow(AccountBlock::Account).to receive(:find).and_return(nil)
        get :logged_user, params: { id: account.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe '#specific_account' do
    let(:account) { create(:account) }

    context 'when the account exists' do
      it 'returns the serialized account with status :ok' do
        allow(AccountBlock::Account).to receive(:find).and_return(account)
        get :specific_account, params: { id: account.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'when the account does not exist' do
      it 'returns an error message with status :ok' do
        allow(AccountBlock::Account).to receive(:find).and_return(nil)
        get :specific_account, params: { id: account.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe '#change_phone_number' do
    let(:account) { create(:account) }

    context 'when the account exists' do
      it 'returns the serialized account with status :ok' do
        allow(AccountBlock::Account).to receive(:find).and_return(account)
        put :change_phone_number, params: { id: account.id, full_phone_number: account.full_phone_number }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe '#change email' do
    let(:account) { FactoryBot.create(:account) }

    context ' will update  valid email ' do
      it 'updates  the email of an account'   do
        put :change_email_address, params: { id: account.id, email: account.email }
        expect(response).to have_http_status(200)
      end
    end
  end
end
