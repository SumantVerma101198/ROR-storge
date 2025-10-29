module BxBlockAddStory
  class CreateAddStoriesController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token

    def index
      friend_ids = current_user.friendships.pluck(:friend_id)
      all_stories = CreateAddStory.where(account_id: [current_user.id, *friend_ids])
      if all_stories.present?
        render json: BxBlockAddStory::CreateAddStorySerializer.new(all_stories).serializable_hash, status: :ok
      else
        render json: { message: "No stories are present" }
      end
    end

    def show
      particular_story = current_user.create_add_stories.find(params[:id])
      return render json: { errors: [
        { Story: 'Not found' },
      ]}, status: :not_found if particular_story.blank?
      json_data = BxBlockAddStory::CreateAddStorySerializer.new(particular_story).serializable_hash
      render json: json_data
    end

    def create
      particular_story = current_user.create_add_stories.new(create_add_story_params)
      if particular_story.save
        render json: BxBlockAddStory::CreateAddStorySerializer.new(particular_story).serializable_hash, status: :created
      else
        render json: { error: particular_story.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      particular_story = current_user.create_add_stories.find(params[:id])
      if particular_story.update(create_add_story_params)
        render json: { message: 'Story succesfully updated' }
      end
    end

    def destroy
      particular_story = current_user.create_add_stories.find(params[:id])
      if particular_story.destroy
        render json: { message: 'Story deleted succesfully!' }, status: :ok
      end
    end

    private

    def create_add_story_params
      params.require(:data)
            .require(:attributes)
            .permit(:mention, :account_id, :location, :image, tags: [])
    end
  end
end