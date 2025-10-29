module BxBlockGroups
    class GroupInvitationSerializer < BuilderBase::BaseSerializer
        attributes :id
        belongs_to :group, foreign_key: :group_id, serializer: BxBlockGroups::GroupSerializer
        attributes :account_ids do |object, params|
            object.group.accounts.pluck(:id)
        end
    end
  end