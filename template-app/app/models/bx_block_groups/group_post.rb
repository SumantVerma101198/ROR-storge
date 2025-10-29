module BxBlockGroups
    class GroupPost < ApplicationRecord
      self.table_name = :group_posts
        belongs_to :account, class_name: "AccountBlock::Account"
        belongs_to :group, class_name: "BxBlockGroups::Group"
        has_many_attached :images
        has_many_attached :videos
    end
  end