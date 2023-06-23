module BxBlockFriendlist
  class FriendRequest < ApplicationRecord
    self.table_name = :friend_requests   
    belongs_to :sender, class_name: 'AccountBlock::Account', foreign_key: 'sender_id'
    belongs_to :receiver, class_name: 'AccountBlock::Account', foreign_key: 'receiver_id'
    enum status: %i[0 1 2], _prefix: :status

    scope :pending, -> { where(status: 0) }
    scope :accepted, -> { where(status: 1) }
    scope :rejected, -> { where(status: 2) }

  
  end
end