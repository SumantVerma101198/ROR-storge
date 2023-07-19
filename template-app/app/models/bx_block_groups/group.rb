module BxBlockGroups
  class Group < ApplicationRecord
    self.table_name = :groups 
    has_many :group_invitations, class_name: "BxBlockGroups::Invitation", dependent: :destroy
    has_many :accounts, through: :group_invitations, class_name: "AccountBlock::Account"
    has_many :group_posts, class_name: "BxBlockGroups::GroupPost", dependent: :destroy
    has_one_attached :image
    attribute :muted, :boolean
    validates :name, uniqueness: true
  end
end