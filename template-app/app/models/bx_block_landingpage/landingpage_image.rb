module BxBlockLandingpage
  class LandingpageImage < ApplicationRecord
    self.table_name = :landingpage_images

    has_one_attached :image
    validates :image, presence: true
  end
end
