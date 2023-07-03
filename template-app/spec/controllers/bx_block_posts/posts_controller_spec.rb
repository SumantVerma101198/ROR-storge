require 'rails_helper'

RSpec.describe BxBlockPosts::PostsController, type: :controller do

  before(:each) do
    @user = FactoryBot.create(:account)
    @token = BuilderJsonWebToken.encode(@user.id)
  end

  let(:account) { FactoryBot.create(:account) }

  describe '#index' do
    context 'when posts are present' do
      let!(:all_posts) { create_list(:post, 3) }
      it 'renders all posts' do
        get :index
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe '#create' do
    context 'create post' do
      let(:email_account) { FactoryBot.create(:email_account) }
      it 'successfully create post' do
        params = {
          data: {
            type: 'post',
            attributes: {
              body: "This is body",
              mention: "@mention",
              account_id: email_account.id
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(200)
      end

      it 'will not successfully create post' do
        params = {
          data: {
            type: 'post',
            attributes: {
              body: "This is body",
              mention: "@mention"
            }
          }
        }
        post :create, params: params
        expect(response).to have_http_status(422)
      end
    end
  end

  describe "#show" do
    context 'show post' do
    let!(:post) { FactoryBot.create(:post) }
      it 'will show a particular post' do
        get :show, params: { id: post.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'not show post' do
      it 'will not show a particular story' do
        get :show, params: { id: 0 }
        expect(JSON.parse(response.body).first).to eq(["errors", [{"Post"=>"Not found"}]])
      end
    end
  end

  describe "#update " do
    context 'update post' do
    let!(:post) { FactoryBot.create(:post) }
      it 'will update a post' do
        put :update, params: {
          id: post.id,
          "data": {
            "attributes": {
              "body": "New data",
              "mention": "@evans",
              "account_id": account&.id
            }
          }
        }
        expect(response).to have_http_status(200)
      end
    end

    context 'not update post' do
      let!(:post) { FactoryBot.create(:post) }
      before do
        allow(BxBlockPosts::Post).to receive(:find).and_return(post)
        allow(post).to receive(:update).and_return(false)
      end
      it 'will not update a post' do
        put :update, params: {
          id: post.id,
          "data": {
            "attributes": {
              "body": "New data",
              "mention": "@evans"
            }
          }
        }
        expect(JSON.parse(response.body)).to eq({ 'message' => 'Post not updated' })
      end
    end
  end

  describe "#destroy" do
    context 'delete post' do
    let!(:post) { FactoryBot.create(:post) }
      it "destroys all posts and returns success message" do
        delete :destroy, params: { id: post.id }
        expect(response).to have_http_status(200)
      end
    end

    context 'not delete post' do
      let!(:post) { FactoryBot.create(:post) }
      before do
        allow_any_instance_of(BxBlockPosts::Post).to receive(:destroy).and_return(false)
        delete :destroy, params: { id: post.id }
      end
      it 'will not delete a post' do
        delete :destroy, params: { id: post.id }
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
