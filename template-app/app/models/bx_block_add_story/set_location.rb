module BxBlockAddStory
  class SetLocation < ApplicationRecord
    has_many :add_stories, class_name: 'BxBlockAddStory::AddStory'
    has_many :posts, class_name: 'BxBlockPosts::Post'
  end
end
