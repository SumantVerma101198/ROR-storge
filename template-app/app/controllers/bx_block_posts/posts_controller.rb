module BxBlockPosts
  class PostsController < ApplicationController

    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token, only: [:chat_and_quick_message]

    # skip_before_action :validate_json_web_token
    # before_action :check_image_video_formate, only: [:create, :update]
    # before_action :check_account_activated

    def index
      posts = BxBlockPosts::Post.all
      if posts.present?
        render json: PostSerializer.new(posts, params: {current_user: current_user}).serializable_hash
      else
        render json: {data: []},
          status: :ok
      end
    end

    def create
      post = BxBlockPosts::Post.new(post_params)
      if post.save
        render json: PostSerializer.new(post).serializable_hash,
        status: :ok
      else
        render json: { error: post.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def show
      post = BxBlockPosts::Post.find_by(id: params[:id])

      return render json: {errors: [
          {Post: 'Not found'},
        ]}, status: :not_found if post.blank?
      json_data = PostSerializer.new(post, params: {current_user: current_user}).serializable_hash
      render json: json_data
    end

    def update
      post = BxBlockPosts::Post.find(params[:id])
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
      post = BxBlockPosts::Post.find_by(id: params[:id])
      if post.destroy
        render json: {message: "Post deleted succesfully!"}, status: :ok
      else
        render json: { message: "Post not deleted!" }, status: :unprocessable_entity
      end
    end

    def chat_and_quick_message
      receiver_id = params[:data][:attributes][:account_id]
      receiver = AccountBlock::Account.find_by(id: receiver_id)

      unless receiver
        render json: { message: "Receiver is not valid or no longer exists" } and return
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
            .permit(:message, :body, :mention, :account_id, :set_location_id, images: [])
    end

    def search_params
      params.permit(:query)
    end

    def format_activerecord_errors(errors)
      result = []
      errors.each do |attribute, error|
        result << { attribute => error }
      end
      result
    end

    def check_image_video_formate
      return if params[:data][:attributes][:images].blank?
      image_formats = %w(image/jpeg image/jpg image/png)
      video_formats = %w(video/mp4 video/mov video/wmv video/flv video/avi video/mkv video/webm)
      params[:data][:attributes][:images].each do |image_data|
        content_type = image_data[:content_type].to_s.split('/').first
        if image_formats.exclude?(image_data[:content_type]) && content_type == 'image'
          render json: {errors: ["The image is unsupported type, supported formates are #{image_formats}"]},
            status: :unprocessable_entity
        elsif video_formats.exclude?(image_data[:content_type]) && content_type == 'video'
          render json: {errors: ["The video is unsupported type, supported formates are #{video_formats}"]},
            status: :unprocessable_entity
        end
      end
    end
  end
end
