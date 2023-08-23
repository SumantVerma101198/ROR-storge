module BxBlockContentManagement
  class Video < ApplicationRecord
    self.table_name = :videos

    belongs_to :folder, class_name: 'BxBlockContentManagement::Folder', optional: true
    has_one_attached :video
    acts_as_taggable_on :tags
    # mount_uploader :video, VideoUploader
    # # Associations
    # belongs_to :attached_item, polymorphic: true
    # # Validations
    # validates_presence_of :video
  end
end
