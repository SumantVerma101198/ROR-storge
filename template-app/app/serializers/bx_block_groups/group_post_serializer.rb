# app/serializers/bx_block_groups/group_post_serializer.rb
module BxBlockGroups
  class GroupPostSerializer < BuilderBase::BaseSerializer
    attributes :id, :content, :group_id, :account_id
    attribute :images do |object, params|
      host = params[:host] || ''
      if object.images.attached?
        object.images.map do |img|
          {
            id: img.id, filename: img.filename,
            url: host + Rails.application.routes.url_helpers.rails_blob_url(img, only_path: true),
            type: img.blob.content_type.split('/')[0]
          }
        end
      else
        []
      end
    end

    attribute :videos do |object, params|
      host = params[:host] || ''
      if object.videos.attached?
        object.videos.map do |img|
          {
            id: img.id, filename: img.filename,
            url: host + Rails.application.routes.url_helpers.rails_blob_url(img, only_path: true),
            type: img.blob.content_type.split('/')[0]
          }
        end
      else
        []
      end
    end
    
  end
end
