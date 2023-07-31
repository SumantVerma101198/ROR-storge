require 'rails_helper'

RSpec.describe BxBlockCommunityforum::CommunityJoinsController, type: :controller do

  before(:all) do
    @account = FactoryBot.create(:account)
    @sender = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@account.id)
    @group = BxBlockAccountGroups::Group.create(name:"group")
    @request =  BxBlockRequestManagement::Request.create!(status:"pending", rejection_reason:"not valid request", account_group_id: @group.id, sender_id: @sender.id)
    @valid_image = fixture_file_upload(Rails.root.join('spec/fixtures/image1.png'), 'image/png')
    @community_forum = BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @account.id)
    @community_forum2 = BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @sender.id)
    @join_request = BxBlockCommunityforum::CommunityJoin.create!(community_forum_id: @community_forum.id, account_id: @account.id, followed: true, status: 'pending', context: "valid reason for reject")
    @join_request2 = BxBlockCommunityforum::CommunityJoin.create!(community_forum_id: @community_forum2.id, account_id: @sender.id, followed: true, status: 'pending', context: "valid reason for reject")
  end

  describe "#create" do
    context "creation" do
      it "when community forum and account both present" do
        post :create, params: { token: @token, community_forum_id: @community_forum, account_id: @sender.id }
        expect(response).to have_http_status(201)
      end
    end

    context "creation" do
      it "when community forum and account both present" do
        post :create, params: { token: @token, community_forum_id: @community_forum.id, account_id: @account.id }
        expect(response).to have_http_status(201)
      end
    end
  end

  describe '#accept' do
    context 'when request is present and user is not an admin' do
      it 'do not updates request' do
        put :accept, params: { token: @token, id: @join_request2.id }
        expect(response).to have_http_status(422)
      end
    end

    context 'user is admin when request is present' do
      it 'updates the request' do
        put :accept, params: { token: @token, id: @join_request.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'when request is not present and user is an admin' do
      it 'not updates the request' do
        put :accept, params: { token: @token, id: 0 }
        expect(response).to have_http_status(404)
      end
    end
  end

  describe '#reject' do
    context 'when request is present and user is not an admin' do
      it 'not updates request' do
        put :reject, params: { token: @token, id: @join_request2.id }
        expect(response).to have_http_status(422)
      end
    end

    context 'when request is present and user is the admin' do
      it 'updates the request' do
        put :reject, params: { token: @token, id: @join_request.id, message: "Valid reason" }
        expect(response).to have_http_status(200)
      end
    end

    # context 'when request is present and user is an admin' do
    #   it 'for request when message is blank' do
    #     put :reject, params: { token: @token, id: @join_request.id }
    #     byebug
    #     expect(response).to have_http_status(200)
    #   end
    # end

    context 'when request is not present and user is an admin' do
      it 'not update the requests' do
        put :reject, params: { token: @token, id: 0 }
        expect(response).to have_http_status(404)
      end
    end
  end

  describe "#index" do
    context "getting users for invite when community does not exists" do
      it "will not show any requests as community does not exists" do
        get :index, params: { token: @token, community_forum_id: 0 }
        expect(response).to have_http_status(404)
      end
    end

    context "getting all requests when admin is present" do
      it "all requests when admin is present" do
        get :index, params: { token: @token, community_forum_id: @community_forum }
        expect(response).to have_http_status(200)
      end
    end

    context "getting requests when admin is not present" do
      it "all requests when admin is not present" do
        get :index, params: { token: @token, community_forum_id: @community_forum2 }
        expect(response).to have_http_status(422)
      end
    end
  end

  describe "#invite" do
    context "getting users for invite" do
      it "inviting users when community form and account exist" do
        post :invite, params: { token: @token, community_forum_id: @community_forum, account_id: @sender.id }
        expect(response).to have_http_status(200)
      end
    end

    context "users getting invite" do
      it "inviting users when community form and account not taken" do
        post :invite, params: { token: @token, community_forum_id: @community_forum }
        expect(response).to have_http_status(422)
      end
    end

    context "getting invitation for users" do
      it "inviting users when community form and account present but user not admin" do
        post :invite, params: { token: @token, community_forum_id: @community_forum2, account_id: @sender.id }
        expect(response).to have_http_status(200)
      end
    end
  end
end