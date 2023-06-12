module BxBlockLandingpage
  class LandingpageImagesController < ApplicationController
    def index
      landingpage_images = LandingpageImage.all

      data = landingpage_images.map do |landingpage_image|
        image_url = landingpage_image.image.attached? ? url_for(landingpage_image.image) : nil

        {
          id: landingpage_image.id,
          created_at: landingpage_image.created_at,
          updated_at: landingpage_image.updated_at,
          image_url: image_url
        }
      end

      render json: { data: data }
    end

    def create
      landingpage_image = LandingpageImage.new
      landingpage_image.image.attach(params[:image])

      render json: { image_url: url_for(landingpage_image.image) } if landingpage_image.save
    end
  end
end
