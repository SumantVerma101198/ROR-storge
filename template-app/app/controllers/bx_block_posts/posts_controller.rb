module BxBlockPosts
  class PostsController < ApplicationController

    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token

    def index
      posts = current_user.posts.all
      if posts.present?
        render json: PostSerializer.new(posts, params: { current_user: current_user }).serializable_hash
      else
        render json: { data: [] },
          status: :ok
      end
    end

    def create
      post = current_user.posts.new(post_params)
      if post.save
        render json: PostSerializer.new(post).serializable_hash,
        status: :ok
      else
        render json: { error: post.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def show
      post = current_user.posts.find(params[:id])

      return render json: { errors: [
          { Post: 'Not found' },
        ]}, status: :not_found if post.blank?
      json_data = PostSerializer.new(post, params: { current_user: current_user }).serializable_hash
      render json: json_data
    end

    def update
      post = current_user.posts.find(params[:id])
      if post.update(post_params)
        render json: { message: 'Post succesfully updated' }
      else
        render json: { message: 'Post not updated' }
      end
    end

    # def search
    #   @posts = Post.where('description ILIKE :search', search: "%#{search_params[:query]}%")
    #   render json: PostSerializer.new(@posts, params: {current_user: current_user}).serializable_hash, status: :ok
    # end

    def destroy
      post = current_user.posts.find(params[:id])
      if post.destroy
        render json: { message: 'Post deleted succesfully!' }, status: :ok
      else
        render json: { message: 'Post not deleted!' }, status: :unprocessable_entity
      end
    end

    def chat_and_quick_message
      receiver_id = params[:data][:attributes][:account_id]
      receiver = AccountBlock::Account.find_by(id: receiver_id)

      unless receiver
        render json: { message: 'Receiver is not valid or no longer exists' } and return
      end

      message = current_user.messages.new(post_params)
      message.account_id = receiver.id

      if message.save
        render json: ::BxBlockChat::PersonalChatMessageSerializer.new(
          message,
          params: { current_user: current_user }
        ).serializable_hash, status: :created
      else
        render json: { errors: message.errors }, status: :unprocessable_entity
      end
    end

    private

    def post_params
      params.require(:data)
            .require(:attributes)
            .permit(:message, :body, :mention, :account_id, :location, :set_location_id, images: [], attachments: [], tags: [])
    end

    def search_params
      params.permit(:query)
    end
  end
end
