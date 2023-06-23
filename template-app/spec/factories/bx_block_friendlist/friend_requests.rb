FactoryBot.define do
	  factory :friend_requests, class: 'BxBlockFriendlist::FriendRequest' do
    sender_id {1485}
    receiver_id {1486}
    status { nil }
  end
end