module BxBlockSettings
	class Event < ApplicationRecord
	self.table_name = :bx_block_settings_events

	 belongs_to :account, class_name: 'AccountBlock::Account'
     has_many :invitations, class_name: 'BxBlockSettings::Invitation', foreign_key: 'event_id'
     has_many :accounts, class_name: 'AccountBlock::Account', through: :invitations

     
     enum category: ["social", "adoption", "fertilization"]

     enum privacy: ["friends", "community"]


    scope :not_deleted, -> { where(deleted: false) }
end
end
