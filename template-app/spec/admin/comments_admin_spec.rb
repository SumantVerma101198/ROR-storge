require 'rails_helper'
require 'spec_helper'
require_relative '../support/devise'

include Warden::Test::Helpers

RSpec.describe Admin::CommentsController, type: :controller do
    render_views
    login_admin
    before(:each) do

      @post_data =FactoryBot.create(:post)
      @comment_data = FactoryBot.create(:comment)
      @account = FactoryBot.create(:account)
    end
    

    describe "get to index" do
      it "get request" do
        get :index, params: { id:  @comment_data.id }
        expect(response).to have_http_status(200)
      end
    end

    describe "show" do
      it "show request" do
        get :show,  params: {id:  @comment_data.id }
        expect(response).to have_http_status(200)
      end
    end


  
  #     describe 'form' do
  #   it 'allows creating a new comment' do
  #     account = create(:account)
  #     get :new

  #     expect(response).to have_http_status(:success)

  #     post :create, params: {
  #       comment: {
  #         account_id: account.id,
  #         comment: 'This is a new comment',
  #         commentable_id: '1',
  #         commentable_type: 'BxBlockPosts::Post'
  #       }
  #     }
  #     expect(response).to have_http_status(:success)
  #   end
  # end

  end