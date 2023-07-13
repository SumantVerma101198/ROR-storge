module BxBlockGroups
  class Group < ApplicationRecord
    self.table_name = :groups 
    has_many :invitations, class_name: "BxBlockGroups::Invitation", dependent: :destroy
    has_many :accounts, through: :invitations, class_name: "AccountBlock::Account"
    has_one_attached :image
    attribute :muted, :boolean
  end
end