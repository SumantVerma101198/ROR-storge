require 'rails_helper'
require 'spec_helper'
include Warden::Test::Helpers

RSpec.describe Admin::CommunityForumsController, type: :controller  do
  render_views
  before(:each) do
    @admin = AdminUser.create(email: 'admin@example.com', password: 'password')
    @admin.save
    @user = FactoryBot.create(:account)
    @community_forum = BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @user.id)
    sign_in @admin
  end
  let(:valid_image) { fixture_file_upload(Rails.root.join('spec/fixtures/image1.png'), 'image/png') }

  let(:community_forum) { BxBlockCommunityforum::CommunityForum.create!(name: Faker::Name.name, description: Faker::Markdown.emphasis, account_id: @admin.id, profile_pic: valid_image, cover_pic: valid_image) }

  let(:user2) { FactoryBot.create(:account) }

  let(:image_jpeg) { 'image/jpeg' }
  let(:image_png) {'image1.png' }

  describe '#index' do
    it 'get all data' do
      @image = fixture_file_upload(image_png, image_jpeg)
      @post = @community_forum.posts.create(account_id: @user.id, body: 'Post with attachments')
      @post.images.attach(@image)

      get :index, params: { id: @community_forum.id }
      expect(response).to have_http_status(200)
      expect(response.body).to include('max-width: 100px; max-height: 100px;')
    end
  end

  describe '#create' do
    it 'will create communtiy forum' do
      params = {
        token: @token,
            name: Faker::Name.name,
            description: Faker::Markdown.emphasis,
            account_id: user2.id,
            profile_pic: valid_image,
            cover_pic: valid_image
          }
      post :create, params: params
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET #show' do
    it 'shows the community forum with posts' do
      @image = fixture_file_upload(image_png, image_jpeg)
      @post = @community_forum.posts.create(account_id: @user.id, body: 'Post with particular attachment')
      @post.images.attach(@image)
      get :show, params: { id: @community_forum.id }
      expect(response).to have_http_status(200)
      expect(response.body).to include('max-width: 100px; max-height: 100px;')
    end
  end

  describe '#destroy' do
    it 'deletes a community forum and associated posts' do
      @image = fixture_file_upload(image_png, image_jpeg)
      @post = @community_forum.posts.create(account_id: @user.id, body: 'Post getting deleted having attachments')
      @post.images.attach(@image)
      delete :destroy, params: { id: @community_forum.id }
      expect(response).to have_http_status(302)
      expect(flash[:notice]).to eq('Community Forum was successfully deleted.')
    end
  end
end
