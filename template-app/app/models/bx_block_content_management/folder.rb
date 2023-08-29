module BxBlockContentManagement
    class Folder < ApplicationRecord
      self.table_name = :folders
      belongs_to :parent, class_name: "BxBlockContentManagement::Folder", optional: true
      has_many :subfolders, class_name: "BxBlockContentManagement::Folder", foreign_key: "parent_folder_id", dependent: :destroy
      has_many :documents, class_name: "BxBlockContentManagement::Document", dependent: :destroy
      has_many :videos, class_name: "BxBlockContentManagement::Video", dependent: :destroy
      validates :name, presence: true
      scope :visible, -> { where(hidden: false) }
      has_many :images, class_name: "BxBlockContentManagement::Image",foreign_key: "folder_id", dependent: :destroy
      has_many :audios, class_name: "BxBlockContentManagement::Audio",foreign_key: "folder_id", dependent: :destroy
    end
  end