module BxBlockContentManagement
    class Folder < ApplicationRecord
      self.table_name = :folders
      belongs_to :parent, class_name: "BxBlockContentManagement::Folder", optional: true
      has_many :subfolders, class_name: "BxBlockContentManagement::Folder", foreign_key: "parent_folder_id", dependent: :destroy
      has_many :documents, class_name: "BxBlockContentManagement::Document", dependent: :destroy
      validates :name, presence: true
      scope :visible, -> { where(hidden: false) }
    end
  end