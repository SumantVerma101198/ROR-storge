class BxBlockContentManagement::AudioSerializer
  include JSONAPI::Serializer
  attributes(:id,:title,:description,:labels,:folder_id,:created_at,:updated_at) 
end
