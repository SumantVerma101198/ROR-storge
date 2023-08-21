module BxBlockContentManagement
  class Document < ApplicationRecord
    self.table_name = :documents

    belongs_to :folder, optional: true
    has_one_attached :file
    attribute :hidden, :boolean, default: false
    scope :visible, -> { where(hidden: false) }
    acts_as_taggable_on :tags

  end
end