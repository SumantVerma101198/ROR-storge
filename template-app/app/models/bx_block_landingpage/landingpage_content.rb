module BxBlockLandingpage
  class LandingpageContent < ApplicationRecord
    self.table_name = :landingpage_contents
    validates :name, presence: true
    validates :content, presence: true
  end
end
