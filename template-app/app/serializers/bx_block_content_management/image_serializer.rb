module BxBlockContentManagement
	class ImageSerializer
  include JSONAPI::Serializer
  attributes(:id,:title,:description,:labels,:folder_id,:created_at,:updated_at)
end
end