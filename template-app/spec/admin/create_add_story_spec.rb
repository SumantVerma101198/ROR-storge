require 'rails_helper'

RSpec.describe Admin::CreateaddstoriesController, type: :controller do
  render_views
  before(:each) do
    @admin = AdminUser.create(email: 'admin@example.com', password: 'password')
    @admin.save
    @user = FactoryBot.create(:account)
    sign_in @admin
    @create_add_story = BxBlockAddStory::CreateAddStory.create(location: 'New York', tags: '@tagged78', account_id: @user.id)
  end

  describe '#index' do
    it 'displays all data of create add stories' do
      @image = fixture_file_upload('image1.png', 'image/jpeg')
      @create_add_story.image.attach(@image)

      get :index, params: { id: @create_add_story.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#index' do
    it 'displays images in the Images column' do
      get :index,  params: { id: @create_add_story.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#create' do
    it 'will create add story' do
      params = {
        token: @token,
            location: "indore",
            account_id: @user.id,
          }
      post :create, params: params
      expect(response).to have_http_status(200)
    end
  end

  describe '#show' do
    it 'show particular add story with image and video' do
      @image = fixture_file_upload('image1.png', 'image/jpeg')
      @create_add_story.image.attach(@image)

      get :show, params: { id: @create_add_story.id }
      expect(response).to have_http_status(200)
    end
  end

  describe '#show' do
    it 'show particular add story' do
      get :show, params: { id: @create_add_story.id }
      expect(response).to have_http_status(200)
    end
  end
end