FactoryBot.define do
  factory :comment,  class: BxBlockComments::Comment do
    commentable_id {create(:post).id}
  	commentable_type { "BxBlockPosts::Post" }
  	comment { "Nice" }
  	account_id {FactoryBot.create(:account).id}
  end
end