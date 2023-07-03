module BxBlockGroups
  class GroupMembership < ApplicationRecord
    self.table_name = :group_memberships
      belongs_to :account, class_name: "AccountBlock::Account"
      belongs_to :group, class_name: "BxBlockGroups::Group"
  end
end