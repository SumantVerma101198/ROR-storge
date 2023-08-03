require 'rails_helper'

RSpec.describe BxBlockCommunityforum::CommunityForumsController, type: :controller do
  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
  end

  let(:valid_image) { fixture_file_upload(Rails.root.join('spec/fixtures/image1.png'), 'image/png') }
  let(:user2) { FactoryBot.create(:account) }

  describe "#index" do
    context "when all data is present" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "shows all forums" do
        get :index, params: { token: @token, search: "product forum" }
        expect(response).to have_http_status(:ok)
      end
    end

    context "when all data is not present" do
      it "not show all forums" do
        get :index, params: { token: @token }
        expect(response).to have_http_status :ok
      end
    end
  end

  describe '#create' do
    context "creating a community forum" do
      it 'will create communtiy forum' do
        params = {
          token: @token,
          data: {
            attributes: {
              name: Faker::Name.name,
              description: Faker::Markdown.emphasis,
              account_id: user2.id,
              profile_pic: valid_image,
              cover_pic: valid_image
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(201)
      end
    end

    context "will not get able to create a community forum" do
      it 'will not create communtiy forum' do
        params = {
          token: @token,
          data: {
            attributes: {
              name: Faker::Name.name,
              account_id: user2.id,
              profile_pic: valid_image,
              cover_pic: valid_image
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(422)
      end
    end
  end

  describe "#show" do
    context "show community forum" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image) }

      it 'will show a particular communty forum' do
        get :show, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#update" do
    context "admin can't update a community forum" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image) }

      it 'admin will not able to update a community forum' do
        put :update, params:{ token:@token,id:community_forum.id,data:{ attributes:{ name:Faker::Name.name } } }
        expect(response).to have_http_status(422)
      end
    end

    context "updating a community forum" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it 'admin will able to update a community forum' do
        put :update, params: { token: @token, id: community_forum.id, data: { attributes: { name: Faker::Name.name } } }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#destroy" do
    context "not destroys community forums" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "not destroys all community forums" do
        delete :destroy, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(422)
      end
    end

    context "destroys community forums" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "destroys all community forums" do
        delete :destroy, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#current_user" do
    context "when a valid token is provided" do
      it "returns the current user" do
        token_id = 1
        token = double("Token", id: token_id)
        account = double(@user)

        allow(AccountBlock::Account).to receive(:find).with(token_id).and_return(account)

        controller.instance_variable_set(:@token, token)

        expect(controller.current_user).to eq(account)
      end
    end

    context "when an invalid token is provided" do
      it "renders an error message" do
        token_id = 0
        token = double("Token", id: token_id)

        allow(AccountBlock::Account).to receive(:find).with(token_id).and_raise(ActiveRecord::RecordNotFound)

        controller.instance_variable_set(:@token, token)

        expect(controller).to receive(:render).with(json: { errors: [{ message: "Please login again."}] }, status: :unprocessable_entity)

        controller.current_user
      end
    end
  end

  describe "#current_user_community_forums" do
    context "when current user have community forums" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "users community forum sorting by name" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        get :current_user_community_forums, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end

    context "when current user have no community forums" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "no forums of current user" do
        put :current_user_community_forums, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#sort_by_name" do
    context "sorting community forum by name" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "users community forum sorting by name" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        get :sort_by_name, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end

    context "not sorting community forum by name" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "users community forum not sorting by name" do
        get :sort_by_name, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#sort_by_newest" do
    context "sorting community forum by newest created" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "users community forum sorting by newest created" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        get :sort_by_newest, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end

    context "not sorting community forum by newest created" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "users community forum not sorting by newest created" do
        get :sort_by_newest, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#sort_by_oldest" do
    context "not sorting community forum by oldest created" do
      let!(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image) }

      it "users community forum not sorting by oldest created" do
        get :sort_by_oldest, params: { token: @token, id: community_forum.id }
        expect(response).to have_http_status(200)
      end
    end

    context "sorting community forum by oldest created" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "users community forum sorting by oldest created" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        get :sort_by_oldest, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#view_forums_admin" do
    let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

    context "show forums for admin" do
      it "will show all forum for admin user" do
        get :view_forums_admin, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#view_forums_non_admin" do
    let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

    context "show forums for non admin" do
      it "will show all forum for non admin user" do
        get :view_forums_non_admin, params: { token: @token }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#non_admin_post_creation" do
    context "not create post when community forums not present" do
      it "will not create post only when community forums not present" do
        post :non_admin_post_creation, params: { token: @token }
        expect(response).to have_http_status(422)
      end
    end

    context "create post when community forums present" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "will create post only when community forums present" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        post :non_admin_post_creation, params: { token: @token, data: { attributes: { account_id: @user.id, community_forum_id: community_forum1, body: "There is no body" } } }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#admin_post_creation" do
    let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: user2.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

    context "not create post when community forums not present" do
      it "will not  create post only when community forums not present" do
        post :admin_post_creation, params: { token: @token, data: { attributes: { community_forum_id: community_forum1.id } } }
        expect(response).to have_http_status(200)
      end
    end

    context "create post when community forums present" do
      let!(:community_forum1) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 1.day.ago) }

      let!(:community_forum2) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id, profile_pic: valid_image, cover_pic: valid_image, created_at: 2.day.ago) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it "will create post only when community forums not present" do
        @user.community_forums << community_forum1
        @user.community_forums << community_forum2
        post :admin_post_creation, params: { token: @token, data: { attributes: { account_id: @user.id, community_forum_id: community_forum1, body: "This is heading with body." } } }
        expect(response).to have_http_status(200)
      end
    end
  end
end