module BxBlockFriendlist
  class BlockedUser < ApplicationRecord
    self.table_name = :blocked_users
    belongs_to :account, class_name: 'AccountBlock::Account', foreign_key: 'account_id'
    belongs_to :blocked_account, class_name: 'AccountBlock::Account', foreign_key: 'blocked_account_id'
  end
end