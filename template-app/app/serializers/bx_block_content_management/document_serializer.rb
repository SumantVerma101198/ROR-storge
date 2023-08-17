module BxBlockContentManagement
  class DocumentSerializer < BuilderBase::BaseSerializer
    attributes :id, :title, :description, :folder_id, :created_at, :updated_at

    attribute :file do |object, _params|
      Rails.application.routes.url_helpers.rails_blob_path(object.file, only_path: true) if object.file.attached?
    end
  end
end
