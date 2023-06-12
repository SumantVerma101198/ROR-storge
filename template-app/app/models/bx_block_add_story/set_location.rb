module BxBlockAddStory
  class SetLocation < ApplicationRecord
    has_many :add_stories, class_name: 'BxBlockAddStory::AddStory'
  end
end
