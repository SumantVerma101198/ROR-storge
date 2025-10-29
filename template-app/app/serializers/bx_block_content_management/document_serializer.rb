module BxBlockContentManagement
  class DocumentSerializer < BuilderBase::BaseSerializer
    attributes :id, :title, :description, :folder_id, :hidden, :created_at, :updated_at

    attribute :file do |object, _params|
      Rails.application.routes.url_helpers.rails_blob_path(object.file, only_path: true) if object.file.attached?
    end

    attribute :tag_list do |obj|
      obj.tag_list
    end
  end
end
