class DeleteAddStoryDataWorker
  include Sidekiq::Worker

  def perform(add_story_id)
    add_story = BxBlockAddStory::CreateAddStory.find_by(id: add_story_id)
    return unless add_story

    if add_story.created_at <= 24.hours.ago
      add_story.destroy
    else
      self.class.perform_in(24.hours, add_story_id)
    end
  end
end
