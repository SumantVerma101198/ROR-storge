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
      usernames = AccountBlock::Account.pluck(:user_name)
      post = current_user.posts.new(post_params)
      if post.save
        if post_params[:tags].present?
          tagged_people = post_params[:tags].map { |element| element.gsub("@", "") }
          notified_account = usernames & tagged_people
          notifications = notified_account.map { |account| posts_notifications('Tagged Notification', 'You were tagged.', AccountBlock::Account.find_by(user_name: account).id, current_user.id) }
        end

        if post_params[:original_post_id].present?
          original_post = Post.find_by(id: post_params[:original_post_id])
          if original_post

            shared_post = current_user.posts.new(
            body: "Shared: #{original_post.body}",
            original_post_id: original_post.id,
            tags: original_post.tags,
            location: original_post.location
            )
            if shared_post.save
              shared_notification = posts_notifications('Shared Notification', 'Your post was shared', original_post.account.id, current_user.id)
            end
          end
        end
        post_serialized = PostSerializer.new(post).serializable_hash
        render json: post_serialized.merge(notifications: notifications, shared_post: shared_post, shared_notification: shared_notification), status: :ok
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
      end
    end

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

    def create_report_notification
      post =  BxBlockPosts::Post.find_by(id: params[:data][:attributes][:post_id])

      if post.present?
        report = current_user&.reports.find_by(post_id: post&.id)
        if !report.present?
          report = BxBlockPosts::Report.new(report_params)
          report.account_id = current_user.id
          if report.save

            report_notification = posts_notifications(report.reason.capitalize, 'Report created', current_user.id, nil)

            render json: { message: "Post reported!", data: post, report_notification: report_notification }, status: :ok
          end
        else
          render json: { message: "Post already reported!" }, status: :ok
        end
      else
         render json: { message: "No Post Available", data: ["No Post Available"] }, status: :ok
      end
    end

    def reported_post_delete_notification
      post = Post.find(delete_post_params[:post_id])
      if post.reports.present?
        account_reported_id = post.reports.first.account_id
        if post.destroy
          notify = posts_notifications('Post Deleted', 'Your reported post has been deleted', account_reported_id, nil)
          render json: { message: "Post deleted!" , data: post, destroyed_notification: notify }, status: :ok
        end
      else
        render json: { message: "Reports are not present on this post" }, status: :ok
      end
    end

    def tagged
      user_name = current_user.user_name
      tagged_posts = BxBlockPosts::Post.all.select { |post| post.tags.include?("@" + user_name) }
      render json: { tagged_posts: tagged_posts }
    end

    def tagged_from_body
      user_name = current_user.user_name
      all_posts = BxBlockPosts::Post.all

      tagged_posts = all_posts.select do |post|
        mentions = post.body.scan(/@\w+/)
        mentions.include?("@" + user_name)
      end

      render json: { tagged_posts: tagged_posts }
    end

    private

    def posts_notifications(headings, contents, account_id, created_by)
      BxBlockNotifications::Notification.create(
        headings: headings,
        contents: contents,
        app_url: '',
        account_id: account_id,
        created_by: created_by
      )
    end

    def report_params
    	params.require(:data).require(:attributes).permit(:post_id, :account_id, :reason)
    end

    def post_params
      params.require(:data)
            .require(:attributes)
            .permit(:message, :body, :mention, :account_id, :location, :set_location_id, :original_post_id, images: [], attachments: [], tags: [])
    end

    def delete_post_params
      params.require(:data).require(:attributes).permit(:post_id)
    end
  end
end
