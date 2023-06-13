module BxBlockAddStory
  class AddStorySerializer < BuilderBase::BaseSerializer
    attributes :id, :text, :mention, :set_location

    attribute :image do |object, params|
      host = params[:host] || ''

      if object.image.attached?
        {
          id: object.image.id,
          url: host + Rails.application.routes.url_helpers.rails_blob_url(
            object.image, only_path: true
          )
        }
      end
    end

    attributes :set_location do |object|
      object&.set_location
    end
  end
end
