module BxBlockAddStory
  class AddStory < ApplicationRecord
    belongs_to :account, class_name: "AccountBlock::Account"
    belongs_to :location, class_name: "BxBlockLocation::Location", optional: true
    belongs_to :set_location, class_name: "BxBlockAddStory::SetLocation", optional: true
    has_one_attached :image, dependent: :destroy
  end
end