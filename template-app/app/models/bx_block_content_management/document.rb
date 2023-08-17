module BxBlockContentManagement
  class Document < ApplicationRecord
    self.table_name = :documents

    belongs_to :folder
    has_one_attached :file
  end
end