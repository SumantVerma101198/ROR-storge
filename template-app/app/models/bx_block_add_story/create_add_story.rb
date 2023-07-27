module BxBlockAddStory
  class CreateAddStory < ApplicationRecord
    self.table_name = :bx_block_add_story_create_add_stories
    belongs_to :account, class_name: "AccountBlock::Account"
    has_one_attached :image, dependent: :destroy
  end
end
