module BxBlockAddStory
  class SetLocationsController < BuilderBase::ApplicationController

    def index
      locations = BxBlockAddStory::SetLocation.all
      render json: BxBlockAddStory::SetLocationSerializer.new(locations).serializable_hash, status: :ok
    end

    def create
      location = BxBlockAddStory::SetLocation.new(location_params)
      if location.save
        render json: BxBlockAddStory::SetLocationSerializer.new(location).serializable_hash, status: :created
      else
        render json: { error: Location.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def location_params
      params.require(:data).require(:attributes).permit(:address)
    end
  end
end