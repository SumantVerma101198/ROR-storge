module BxBlockGroups
    class GroupSerializer < BuilderBase::BaseSerializer
        attributes :id, :name, :admin
        has_many :group_invitations
        attribute :image do |object, params|  
            if object.image.attached?
              Rails.application.routes.url_helpers.rails_blob_path(object.image, only_path: true)
            end
          end
    end
  end