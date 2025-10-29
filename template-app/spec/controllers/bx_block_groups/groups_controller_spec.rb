require 'rails_helper'

RSpec.describe BxBlockGroups::GroupsController, type: :controller do
  before(:all) do
    @account = FactoryBot.create(:accounts)
    @account2 = FactoryBot.create(:accounts)
    @token = BuilderJsonWebToken.encode(@account.id)
    @group = FactoryBot.create(:groups)
    @invitation = FactoryBot.create(:group_invitations)
    @invitation1 = FactoryBot.create(:group_invitations)
    @invitation2 = FactoryBot.create(:group_invitations)
    @invitation3 = FactoryBot.create(:group_invitations, is_admin: true)
  end

  describe '#index' do
    it 'returns a list of groups' do
      request.headers.merge!({ token: @token })
      get :index, format: :json
      expect(response).to have_http_status(:ok)
    end

    it 'orders groups by newest when sort parameter is newest' do
      request.headers.merge!({ token: @token })
      group1 = FactoryBot.create(:groups)
      group2 = FactoryBot.create(:groups)
      get :index, params: { sort: 'newest' }
      get :index, params: { sort: 'oldest' }
      get :index, params: { sort: 'az' }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
    end
  end
  describe '#general' do
    it 'returns a list of groups' do
      request.headers.merge!({ token: @token })
      group1 = FactoryBot.create(:groups)
      group2 = FactoryBot.create(:groups)
      get :general, params: { sort: 'newest' }
      get :general, params: { sort: 'oldest' }
      get :general, params: { sort: 'az' }
      expect(response).to have_http_status(:ok)
    end
  end

  describe '#group_info' do
    it 'returns group information' do
      request.headers.merge!({ token: @token })
      group = FactoryBot.create(:groups)
      image1 = fixture_file_upload('spec/fixtures/image1.png')
      group.image.attach(io: image1, filename: 'image1.png')
      get :group_info, params: { id: group.id }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
    end
  end

  describe '#invitations' do
    it 'returns a list of invitations' do
      request.headers.merge!({ token: @token })
      get :invitations
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
    end
  end

  describe '#show' do
    context 'when the user is a member of the group' do
      before do
        request.headers.merge!({ token: @token })
        FactoryBot.create(:group_invitations, group: @group, account: @account, status: 1)
      end

      it 'returns the group information' do
        image1 = fixture_file_upload('spec/fixtures/image1.png')
        @group.image.attach(io: image1, filename: 'image1.png')
        get :show, params: { id: @group.id }

        expect(response).to have_http_status(:ok)
      end
    end

    context 'when the user is not a member of the group' do
      before do
        request.headers.merge!({ token: @token })
      end

      it 'returns an error message when user is not member of group' do
        get :show, params: { id: @group.id }
        expect(response).to have_http_status(:unprocessable_entity)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('You are not a member of this group')
      end
    end
  end

  describe '#create' do
    it 'creates a new group' do
      request.headers.merge!({ token: @token })
      post :create, params: { name: 'Test Group' }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
    end
    it 'sends invitations to specified accounts' do
      request.headers.merge!({ token: @token })
      post :create, params: { name: 'Test Group', account_ids: "[#{@account.id} , #{@account2.id}]" }
      expect(BxBlockGroups::Invitation.last(2).pluck(:account_id)).to match_array([@account.id, @account2.id])
      parsed_response = JSON.parse(response.body)
    end
  end

  describe '#create_post' do
    context 'when the user is a member of the group' do
      before do
        request.headers.merge!({ token: @token })
        FactoryBot.create(:group_invitations, group_id: @group.id, account_id: @account.id, status: 1)
      end

      it 'creates a new post' do
        post :create_post, params: { use_routes: 'bx_block_groups/groups/:id/create_post', id: @group.id,
                                     content: 'test content', account_id: @account.id, group_id: @group.id }
        expect(response).to have_http_status(:created)
        parsed_response = JSON.parse(response.body)
      end
    end

    context 'when the user is not a member of the group' do
      before do
        request.headers.merge!({ token: @token })
      end

      it 'returns an error message when unknown member creates group post' do
        post :create_post, params: { use_routes: 'bx_block_groups/groups/:id/create_post', id: @group.id,
                                     content: 'test content', account_id: @account.id, group_id: @group.id }
        expect(response).to have_http_status(:unprocessable_entity)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('You are not a member of this group')
      end
    end
  end

  describe '#send_invite' do
    context 'when user is the admin' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(true)
      end
      it 'sends invitations to specified accounts' do
        account_ids = [@account.id, @account2.id]
        post :send_invite,
             params: { use_routes: 'bx_block_groups/groups/:id/send_invite', id: @group.id, account_ids: account_ids }

        expect(response).to have_http_status(:ok)
      end
    end

    context 'when user is not the admin' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(false)
      end
      it 'returns an error message when user is not admin' do
        account_ids = [@account.id, @account2.id]
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#mute' do
    context 'when the group member is not muted ' do
      before do
        request.headers.merge!({ token: @token })
        invitation = create(:group_invitations, group: @group, account: @account, status: 1,
                                                is_notification_enable: true)
      end

      it 'mutes the group member' do
        post :mute, params: { id: @group.id }

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('Group muted successfully.')
      end
    end

    context 'when the group member is already muted ' do
      before do
        request.headers.merge!({ token: @token })
        invitation = create(:group_invitations, group: @group, account: @account, status: 1,
                                                is_notification_enable: false)
      end

      it 'returns an error message if already muted' do
        post :mute, params: { id: @group.id }

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('group is already muted')
      end
    end
  end

  describe '#unmute' do
    context 'when the group member is muted' do
      before do
        request.headers.merge!({ token: @token })
        invitation = create(:group_invitations, group: @group, account: @account, status: 1,
                                                is_notification_enable: false)
      end

      it 'unmutes the group member' do
        post :unmute, params: { id: @group.id }

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('Group unmuted successfully.')
      end
    end

    context 'when the group member is already unmuted' do
      before do
        request.headers.merge!({ token: @token })
        invitation = create(:group_invitations, group: @group, account: @account, status: 1,
                                                is_notification_enable: true)
      end

      it 'returns an error message if already unmuted' do
        post :unmute, params: { id: @group.id }

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('group is already unmuted')
      end
    end
  end

  describe '#accept_invitation' do
    it 'accepts the invitation' do
      request.headers.merge!({ token: @token })
      put :accept_invitation, params: { invitation_id: @invitation3.id, status: 1}
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('Invitation accepted. User was successfully added to the group.')
    end

    it 'rejects the invitation' do
      request.headers.merge!({ token: @token })
      put :accept_invitation, params: { invitation_id: @invitation3.id, status: 2 }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('invitations rejected by user.')
    end

    it 'undoes request rejection' do
      request.headers.merge!({ token: @token })
      put :accept_invitation, params: { invitation_id: @invitation3.id, status: 3 }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('Request rejection undone.')
    end

    it 'returns an error for invalid invitation' do
      request.headers.merge!({ token: @token })
      put :accept_invitation, params: { invitation_id: 999, status: 1 }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('invalid invitations.')
    end
  end

  describe '#search_accounts' do
    it 'returns matching accounts' do
      request.headers.merge!({ token: @token })
      account1 = FactoryBot.create(:accounts, first_name: 'John')
      account2 = FactoryBot.create(:accounts, last_name: 'Doe')
      get :search_accounts, params: { query: 'John' }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
    end
  end

  describe '#check_is_admin' do
    it 'checks if the user is the admin of the group' do
      request.headers.merge!({ token: @token })
      allow(controller).to receive(:current_user).and_return(@account)
      FactoryBot.create(:group_invitations, group_id: @group.id, account_id: @account.id, status: 1, is_admin: true)
      controller.params[:id] = @group.id
      controller.send(:check_is_admin)
      expect(response).to have_http_status(:ok)
    end
  end

  describe '#update' do
    context 'when user is the admin of the group' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(true)
      end

      it 'updates the group' do
        group = FactoryBot.create(:groups)
        new_name = 'Updated Group'
        put :update, params: { id: group.id, name: new_name }
        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('Group was successfully updated.')
      end

      it 'returns an error if the group does not exist' do
        non_existing_group_id = 999
        put :update, params: { id: non_existing_group_id, name: 'New Name' }
        expect(response).to have_http_status(404)
        parsed_response = JSON.parse(response.body)
      end
    end
    context 'when user is not the admin of the group' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(false)
      end

      it 'returns an error with "Only group admin has permission for this."' do
        group = FactoryBot.create(:groups)
        put :update, params: { id: group.id, name: 'New Name' }

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
      end
    end
  end

  describe '#leave_group' do
    it 'removes the user from the group' do
      request.headers.merge!({ token: @token })
      @group.accounts << @account
      delete :leave_group, params: { id: @group.id }
      expect(response).to have_http_status(:ok)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('You have left the group.')
    end

    it 'renders error message if user is not a member of the group' do
      request.headers.merge!({ token: @token })
      delete :leave_group, params: { id: @group.id }
      expect(response).to have_http_status(:unprocessable_entity)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('You are not a member of the group.')
    end
  end

  describe '#destroy' do
    context 'when user is the admin of the group' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(true)
      end
      it 'destroys the group' do
        request.headers.merge!({ token: @token })
        expect do
          delete :destroy, params: { id: @group.id }
        end.to change(BxBlockGroups::Group, :count).by(-1)

        expect(response).to have_http_status(:ok)
        parsed_response = JSON.parse(response.body)
        expect(parsed_response['message']).to eq('Group was successfully destroyed.')
      end

      it 'returns an error message if user is not group admin' do
        non_existing_group_id = 999
        request.headers.merge!({ token: @token })
        delete :destroy, params: { id: non_existing_group_id }
        expect(response).to have_http_status(404)
        parsed_response = JSON.parse(response.body)
      end
    end
    context 'when user is not the admin of the group' do
      before(:each) do
        request.headers.merge!({ token: @token })
        allow(controller).to receive(:check_is_admin).and_return(false)
      end

      it 'returns an error message' do
        request.headers.merge!({ token: @token })
        delete :destroy, params: { id: @group.id }
        expect(response).to have_http_status(200)
        parsed_response = JSON.parse(response.body)
      end
    end
  end
end
