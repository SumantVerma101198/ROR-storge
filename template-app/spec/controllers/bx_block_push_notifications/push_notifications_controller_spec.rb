require 'rails_helper'

RSpec.describe BxBlockPushNotifications::PushNotificationsController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @new_user = FactoryBot.create(:email_account)
    @token = BuilderJsonWebToken.encode(@user.id)
    @push_notification = BxBlockPushNotifications::PushNotification.create( account_id: @user.id, push_notificable_id: @user.id, push_notificable_type: 'AccountBlock::Account', remarks: "Test push notification", is_read: false)
  end

  describe '#index' do
    context 'show all notifications' do
      let(:account) { FactoryBot.create(:account) }

      it 'should pass when list of push notifications present' do
        token = BuilderJsonWebToken::JsonWebToken.encode(@user.id)
        get :index, params:{ token: @token, current_user: @user.id }
        expect(response).to have_http_status :ok
      end
    end
  end

  describe '#show' do
    let(:account) { FactoryBot.create(:account) }
    let(:action) { '/bx_block_push_notification/push_notifications' }

    it 'should pass when push notification not found' do
      get :show, params:{use_route: action, token: @token, current_user: @user.id }
      expect(response).to have_http_status :not_found
    end

    it 'should pass when push notification show' do
      get :show, params:{use_route: action, token: @token, current_user: @user.id, id: @push_notification.id  }
      expect(response).to have_http_status :ok
    end
  end

  describe '#create' do
    context 'create notifications' do
      it 'will create push notifications' do
        post :create, params: { token: @token, account_id: @user.id ,data: { attributes: { push_notificable_type: "AccountBlock::Account", push_notificable_id: @new_user.id, remarks: "Notifications"  } } }
        expect(response).to have_http_status(200)
      end
    end

    context 'not create notifications' do
      it 'will not create push notifications' do
        post :create, params: { token: @token, account_id: @user.id ,data: { attributes: { push_notificable_type: "AccountBlock::Account", remarks: "Notifications"  } } }
        expect(response).to have_http_status(422)
      end
    end
  end

  describe '#update' do
    let(:account) { FactoryBot.create(:account) }
    let(:action) { '/bx_block_push_notification/push_notifications' }

    it 'should pass when Push notification not found' do
      token = BuilderJsonWebToken::JsonWebToken.encode(account.id)
      put :update, params:{use_route: action, token: token, current_user: @user.id, data: { attributes: { remarks: "Test push notification", is_read: false} } }
      expect(response).to have_http_status :not_found
    end

    it 'should pass when Push notification updated succesfully' do
      put :update, params:{use_route: action, token: @token, id: @push_notification.id, current_user: @user.id, push_notificable_id: account.id, data: { attributes: { remarks: "Test push notification", is_read: false} } }
      expect(response).to have_http_status :ok
    end

    it 'should pass when Push notification not updated succesfully' do
      put :update, params:{use_route: action, token: @token, id: @push_notification.id, data: {  remarks: 'Test push notification', is_read: 'false' } }
      expect(response).to have_http_status :unprocessable_entity
    end
  end
end
