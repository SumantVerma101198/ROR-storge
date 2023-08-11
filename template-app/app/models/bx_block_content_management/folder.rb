module BxBlockContentManagement
    class Folder < ApplicationRecord
      self.table_name = :folders
      belongs_to :parent, class_name: "BxBlockContentManagement::Folder", optional: true
      has_many :subfolders, class_name: "BxBlockContentManagement::Folder", foreign_key: "parent_id", dependent: :destroy
      has_many :documents, class_name: "BxBlockContentManagement::Document", dependent: :destroy
    end
  end