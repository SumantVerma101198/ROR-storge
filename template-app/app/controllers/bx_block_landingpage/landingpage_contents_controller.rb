module BxBlockLandingpage
  class LandingpageContentsController < ApplicationController
    def index
      landingpage_contents = LandingpageContent.all
      render json: { contents: landingpage_contents }, status: :ok
    end

    def create
      landingpage_content = LandingpageContent.new(content_params)

      render json: { message: 'Content stored successfully' }, status: :created if landingpage_content.save
    end

    private

    def content_params
      params.require(:landingpage_content).permit(:name, :content)
    end
  end
end
