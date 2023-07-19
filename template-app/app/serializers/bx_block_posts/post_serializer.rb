module BxBlockPosts
  class PostSerializer < BuilderBase::BaseSerializer

    attributes *[
        :id,
        :body,
        :mention,
        :location,
        :account_id,
        :tags
    ]

      attributes :location do |object|
        object.location
      end

    attribute :model_name do |object|
      object.class.name
    end

    attribute :reason do |object|
      object.reports[0].reason rescue nil
    end

    attribute :images do |object, params|
      host = params[:host] || ''
      if object.images.attached?
        object.images.map { |image|
          {
              id: image.id,
              url: host + Rails.application.routes.url_helpers.rails_blob_url(
                image, only_path: true
              )
          }
        }
      end
    end



    attributes :post_likes_count do |post|
      BxBlockLike::Like.where(likeable_id: post&.id).all.count
    end

     attributes :post_comment_count do |post|
      post.comments.where(parent_id: nil).count rescue 0
    end

    attributes :is_like_by_current_user do |post, params|
      # user = post&.account_id
      current_user_id = params[:current_user_id] if params[:current_user_id].present?
      likes = post.likes.pluck(:like_by_id)
      likes.include?(current_user_id) ? true : false
    end
  end
end
