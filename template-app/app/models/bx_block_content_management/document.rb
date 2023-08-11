module BxBlockContentManagement
    class Document < ApplicationRecord
      self.table_name = :documents

      belongs_to :folder
      
    end
  end