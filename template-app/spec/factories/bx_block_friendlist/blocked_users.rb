FactoryBot.define do
  factory :blocked_users, class: 'BxBlockFriendlist::BlockedUser' do
    association :account, factory: :accounts
    association :blocked_account, factory: :accounts
  end
end