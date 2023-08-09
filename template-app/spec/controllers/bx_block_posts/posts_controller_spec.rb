require 'rails_helper'

RSpec.describe BxBlockPosts::PostsController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
  end

  let(:account) { FactoryBot.create(:account) }

  describe '#index' do
    context 'when posts are present' do
      let!(:all_posts1) { create_list(:post, 3) }
      let!(:all_posts2) { create_list(:post, 3) }

      before do
        allow(controller).to receive(:current_user).and_return(@user)
      end

      it 'renders all posts' do
        @user.posts << all_posts1
        @user.posts << all_posts2
        get :index, params: { token: @token }
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when posts are not present' do
      let!(:all_posts) { create_list(:post, 3) }
      it 'renders all posts' do
        get :index, params: { token: @token }
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#create' do
    context 'create post' do
      let(:email_account) { FactoryBot.create(:email_account) }
      it 'will not successfully create post' do
        params = {
          token: @token,
          data: {
            type: 'post',
            attributes: {
            tags: "@user_name100"
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(422)
      end
    end

    context 'create post' do
      let(:email_account) { FactoryBot.create(:email_account) }
      let(:original_post) { FactoryBot.create(:post) }

      it 'successfully create post with original_post_id' do
        params = {
          token: @token,
          data: {
            type: 'post',
            attributes: {
              body: "This is body",
              tags: [email_account.user_name],
              account_id: email_account.id,
              original_post_id: original_post.id
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(200)
      end

      it 'successfully create post without original_post_id' do
        params = {
          token: @token,
          data: {
            type: 'post',
            attributes: {
              body: "This is body",
              tags: [email_account.user_name],
              account_id: email_account.id
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#show" do
    context 'show post' do
    let!(:post) { FactoryBot.create(:post, account: @user) }
      it 'will show a particular post' do
        get :show, params: { token: @token, id: post.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'not show post' do
      it 'will not show a particular story' do
        get :show, params: { token: @token, id: 0 }
        expect(response).to have_http_status(404)
      end
    end
  end

  describe "#update " do
    context 'update post' do
    let!(:post) { FactoryBot.create(:post, account: @user) }
      it 'will update a post' do
        put :update, params: {
          token: @token,
          id: post.id,
          "data": {
            "attributes": {
              "body": "New data",
              "tags": "@evans",
              "account_id": account&.id
            }
          }
        }
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "#destroy" do
    context 'delete post' do
    let!(:post) { FactoryBot.create(:post, account: @user) }
      it "destroys all posts and returns success message" do
        delete :destroy, params: { token: @token, id: post.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'not delete post' do
      let!(:post) { FactoryBot.create(:post, account: @user) }
      before do
        allow_any_instance_of(BxBlockPosts::Post).to receive(:destroy).and_return(false)
        delete :destroy, params: { token: @token, id: post.id }
      end
      it 'will not delete a post' do
        delete :destroy, params: { token: @token, id: post.id }
        expect(JSON.parse(response.body)).to eq({ 'message' => 'Post not deleted!' })
      end
    end
  end

  describe "#chat_and_quick_message" do
    it "creates a chat and quick message between two users" do
      post :chat_and_quick_message, params: { token: @token, data: { attributes: { message: "Good Evening", is_mark_read: false, account_id: @user.id } } }
      expect(response).to have_http_status(201)
    end

    it "does not creates a chat and quick message between two users" do
      post :chat_and_quick_message, params: { token: @token, data: { attributes: { message: "Hye, everyone", is_mark_read: false } } }
      expect(response).to have_http_status(200)
    end
  end
end
