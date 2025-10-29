module BxBlockContentManagement
  class FolderSerializer < BuilderBase::BaseSerializer
    attributes :id, :name, :parent_folder_id, :created_at, :updated_at
    # has_many :documents

    attribute :document do |object|
      object.documents
    end
  end
end
