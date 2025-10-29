module BxBlockAddStory
  class CreateAddStory < ApplicationRecord
    self.table_name = :bx_block_add_story_create_add_stories
    after_create :schedule_deletion
    belongs_to :account, class_name: "AccountBlock::Account"
    has_one_attached :image, dependent: :destroy

    private

    def schedule_deletion
      unless Rails.env.test?
        DeleteAddStoryDataWorker.perform_in(24.hours, id)
      end
    end
  end
end
