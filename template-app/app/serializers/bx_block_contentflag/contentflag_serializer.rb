class BxBlockContentflag::ContentflagSerializer
  include JSONAPI::Serializer
  attributes 

   attributes :account do |object|
        object.account
      end
      
   attributes :location do |object|
        object.location
      end

    attribute :model_name do |object|
      object.class.name
    end

    attribute :reason do |object|
      object.reports[0].reason rescue nil
    end

    attribute :user_id do |object| 
    	object.account_id
    end

    attribute :post_id do |object| 
    	object.id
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
