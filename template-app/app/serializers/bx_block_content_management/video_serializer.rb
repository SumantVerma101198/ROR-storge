module BxBlockContentManagement
  class VideoSerializer < BuilderBase::BaseSerializer
    attributes :id, :title, :description, :folder_id, :video, :created_at, :updated_at
  
    attribute :video do |object, _params|
      Rails.application.routes.url_helpers.rails_blob_path(object.video, only_path: true) if object.video.attached?
    end

    attribute :tag_list do |obj|
      obj.tag_list
    end
  end
end
