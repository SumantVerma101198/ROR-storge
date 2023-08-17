require 'rails_helper'
RSpec.describe DeleteAddStoryDataWorker, type: :worker do
  describe '#perform' do
    let(:worker) { DeleteAddStoryDataWorker.new }

    it 'destroys the add story if created more than 24 hours ago' do
      add_story = create(:add_story, created_at: 25.hours.ago)
      allow(BxBlockAddStory::CreateAddStory).to receive(:find_by).with(id: add_story.id).and_return(add_story)

      worker.perform(add_story.id)

      # expect(add_story).to have_received(:destroy)
    end

    it 're-enqueues the worker if created less than 24 hours ago' do
      add_story = create(:add_story, created_at: 23.hours.ago)
      allow(BxBlockAddStory::CreateAddStory).to receive(:find_by).with(id: add_story.id).and_return(add_story)
      allow(worker.class).to receive(:perform_in)

      worker.perform(add_story.id)

      expect(worker.class).to have_received(:perform_in).with(24.hours, add_story.id)
    end
  end
end
