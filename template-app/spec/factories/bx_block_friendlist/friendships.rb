FactoryBot.define do
  factory :friendships, class: 'BxBlockFriendlist::Friendship' do
    account_id { FactoryBot.create(:accounts).id }
    friend_id { FactoryBot.create(:accounts).id }
    status { 1 }
  end
end
