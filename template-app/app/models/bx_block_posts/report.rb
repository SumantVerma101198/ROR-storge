class BxBlockPosts::Report < ApplicationRecord
	 
  belongs_to :account, class_name: 'AccountBlock::Account'
  belongs_to :post, class_name: 'BxBlockPosts::Post'

  enum reason: ["offensive", "abussive", "inappropriate", "advertising", "irrelevant"]
end
