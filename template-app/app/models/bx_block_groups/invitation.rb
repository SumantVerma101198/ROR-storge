module BxBlockGroups
  class Invitation < ApplicationRecord
    self.table_name = :group_invitations
      belongs_to :account, class_name: "AccountBlock::Account"
      belongs_to :group, class_name: "BxBlockGroups::Group"
  end
end