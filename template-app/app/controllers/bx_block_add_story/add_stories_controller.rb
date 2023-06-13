module BxBlockAddStory
  class AddStoriesController < ApplicationController

    def index
      all_stories = BxBlockAddStory::AddStory.all
      if all_stories.present?
        render json: BxBlockAddStory::AddStorySerializer.new(all_stories).serializable_hash, status: :ok
      else
        render json: { message: "Stories are empty" }
      end
    end

    def show
      particular_story = BxBlockAddStory::AddStory.find_by(id: params[:id])
      if particular_story.present?
        render json: BxBlockAddStory::AddStorySerializer.new(particular_story).serializable_hash, status: :ok
      else
        render json: { message: "Following story not present" }
      end
    end

    def create
      particular_story = BxBlockAddStory::AddStory.new(add_story_params)
      if particular_story.save
        render json: BxBlockAddStory::AddStorySerializer.new(particular_story).serializable_hash, status: :created
      else
        render json: { error: particular_story.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      particular_story = BxBlockAddStory::AddStory.find(params[:id])
      if particular_story.update(add_story_params)
        render json: { message:  'Story succesfully updated' }
      else
        render json: { message:  'Story not updated' }
      end
    end

    def destroy
      particular_story = BxBlockAddStory::AddStory.find(params[:id])
      particular_story.destroy
      render json: { message:  'Story succesfully deleted'}
    end

    private

    def add_story_params
      params.require(:data)
            .require(:attributes)
            .permit(:text, :mention, :account_id, :set_location_id, :image)
    end
  end
end
