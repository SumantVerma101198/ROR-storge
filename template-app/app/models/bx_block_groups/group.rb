module BxBlockGroups
  class Group < ApplicationRecord
    self.table_name = :groups 
    has_many :group_memberships, class_name: "BxBlockGroups::GroupMembership"
    has_many :accounts, through: :group_memberships, class_name: "AccountBlock::Account"
    has_one_attached :image
    accepts_nested_attributes_for :group_memberships

  end
end