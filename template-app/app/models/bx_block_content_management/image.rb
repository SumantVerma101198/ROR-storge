module BxBlockContentManagement
  class Image < ApplicationRecord
    self.table_name = :images

     belongs_to :folder, class_name: "BxBlockContentManagement::Folder",optional: true
     validate :validate_labels_count
     validate :validate_unique_labels

  private

  def validate_labels_count
    errors.add(:labels, 'cannot exceed 10') if labels.size > 10
  end

  def validate_unique_labels
    errors.add(:labels, 'must be unique') if labels.uniq.size != labels.size
  end
    # mount_uploader :image, ImageUploader

    # # Associations
    # belongs_to :attached_item, polymorphic: true

    # # Validations
    # validates_presence_of :image
  end
end
