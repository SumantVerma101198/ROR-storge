 FactoryBot.define do
  factory :like,  class: BxBlockLike::Like do
  	likeable_id {FactoryBot.create(:post).id}
  	likeable_type {"BxBlockPosts::Post"}
    like_by_id {FactoryBot.create(:account).id}
  end
end   
    