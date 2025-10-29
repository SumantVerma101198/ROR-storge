require 'rails_helper'
require 'spec_helper'
include Warden::Test::Helpers

RSpec.describe Admin::PostsController, type: :controller  do
  render_views
  before(:each) do
    @admin = AdminUser.create(email: 'admin@example.com', password: 'password')
    @admin.save
    @user = FactoryBot.create(:account)
    sign_in @admin
    @post = BxBlockPosts::Post.create(body: "This is description of body", tags: "@tagged78", account_id: @user.id)
  end

  let(:user2) { FactoryBot.create(:account) }

  describe '#index' do
    it 'get all data' do
      get :index, params: { id: @post.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#index' do
    it 'get all data with images and videos' do
      @image = fixture_file_upload('image1.png', 'image/jpeg')
      @post.images.attach(@image)

      get :index, params: { id: @post.id }
      expect(response).to have_http_status(200)
      expect(response.body).to include('max-width: 50px; max-height: 50px;')
    end
  end

  describe '#create' do
    it 'will create posts' do
      params = {
        token: @token,
            body: Faker::Markdown.emphasis,
            account_id: user2.id,
          }
      post :create, params: params
      expect(response).to have_http_status(200)
    end
  end

  describe '#show' do
    it 'show particular post' do
      @image = fixture_file_upload('image1.png', 'image/jpeg')
      @post.images.attach(@image)
      get :show, params: { id: @post.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#show' do
    it 'show particular post with no images' do
      get :show, params: { id: @post.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#destroy' do
    it 'deletes a community forum and associated posts' do
      delete :destroy, params: { id: @post.id }
      expect(response).to have_http_status(302)
      expect(flash[:notice]).to eq('post deleted  successfully .')
    end
  end
end
