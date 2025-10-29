module BxBlockAddStory
  class AddStoriesController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token

    def index
      all_stories = current_user.add_stories.all
      if all_stories.present?
        render json: BxBlockAddStory::AddStorySerializer.new(all_stories).serializable_hash, status: :ok
      else
        render json: { message: "Stories are empty" }
      end
    end

    def show
      particular_story = current_user.add_stories.find(params[:id])
      return render json: { errors: [
        { Story: 'Not found' },
      ]}, status: :not_found if particular_story.blank?
      json_data = BxBlockAddStory::AddStorySerializer.new(particular_story).serializable_hash
      render json: json_data
    end

    def create
      particular_story = current_user.add_stories.new(add_story_params)
      if particular_story.save
        render json: BxBlockAddStory::AddStorySerializer.new(particular_story).serializable_hash, status: :created
      else
        render json: { error: particular_story.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      particular_story = current_user.add_stories.find(params[:id])
      if particular_story.update(add_story_params)
        render json: { message:  'Story succesfully updated' }
      else
        render json: { message:  'Story not updated' }
      end
    end

    def destroy
      particular_story = current_user.add_stories.find(params[:id])
      if particular_story.destroy
        render json: { message: 'Story deleted succesfully!' }, status: :ok
      else
        render json: { message: 'Story not deleted!' }, status: :unprocessable_entity
      end
    end

    private

    def add_story_params
      params.require(:data)
            .require(:attributes)
            .permit(:text, :mention, :account_id, :set_location_id, :image)
    end
  end
end