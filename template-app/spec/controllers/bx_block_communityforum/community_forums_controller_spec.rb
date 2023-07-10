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
        get :index, params: { token: @token }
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

        expect(controller).to receive(:render).with(json: {errors: [{message: "Please login again."}]}, status: :unprocessable_entity)

        controller.current_user
      end
    end
  end
end