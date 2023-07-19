# app/serializers/bx_block_groups/group_post_serializer.rb
module BxBlockGroups
  class GroupPostSerializer < BuilderBase::BaseSerializer
    attributes :id, :content ,:group_id , :account_id
    attribute :images do |object, params|
      if object.images.attached?
        object.images.map do |img| 
          if Rails.env.production?
              img.service_url
          else
            Rails.application.routes.url_helpers.rails_blob_path(
              img, only_path: true)
          end
        end
      end
    end
      
    attribute :videos do |object, params|
      if object.videos.attached?
        object.videos.map do |video| 
          if Rails.env.production?
              video.service_url
          else
            Rails.application.routes.url_helpers.rails_blob_path(
              video, only_path: true)
          end
        end
      end
    end

  end
end
