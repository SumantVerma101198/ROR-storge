module BxBlockFriendlist
  class Friendship < ApplicationRecord
    self.table_name = :friendships
    belongs_to :account, class_name: 'AccountBlock::Account', foreign_key: 'account_id'
    belongs_to :friend, class_name: 'AccountBlock::Account', foreign_key: 'friend_id'
  end
end
