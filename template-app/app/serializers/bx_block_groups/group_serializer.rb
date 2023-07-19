module BxBlockGroups
    class GroupSerializer < BuilderBase::BaseSerializer
        attributes :id, :name, :admin
        attribute :image do |object, params|  
            if object.image.attached?
              Rails.application.routes.url_helpers.rails_blob_path(object.image, only_path: true)
            end
        end
        attribute :Invitations do |object, params|
            group_invitations = object.group_invitations.pluck(:id)
            accounts = object.accounts.pluck(:id)
      
            combined_data = group_invitations.zip(accounts).map { |invitation_id, account_id| { invitation_id: invitation_id, account_id: account_id } }
      
            { data: combined_data }
        end
      
        def relationships
          super.merge(combined_data: { data: combined_data })
        end
      
    end
end