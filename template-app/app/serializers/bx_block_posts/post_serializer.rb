module BxBlockPosts
  class PostSerializer < BuilderBase::BaseSerializer

    attributes *[
        :id,
        :body,
        :mention,
        :location
    ]

      attributes :location do |object|
        object&.set_location
      end

    attribute :model_name do |object|
      object.class.name
    end

    attribute :images do |object, params|
      host = params[:host] || ''

      if object.images.attached?
        object.images.map { |image|
          {
              id: image.id,
              url: host + Rails.application.routes.url_helpers.rails_blob_url(
                image, only_path: true
              )
          }
        }
      end
    end
  end
end
