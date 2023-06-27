module BxBlockSettings
	class Event < ApplicationRecord
	self.table_name = :bx_block_settings_events
     has_many :invitations, class_name: 'BxBlockSettings::Invitation', foreign_key: 'event_id'
     has_many :accounts, class_name: 'AccountBlock::Account', through: :invitations

     # enum privacy: ["friends", "community"]
     enum category: ["social", "adoption", "fertilization"]

     enum privacy: ["Public", "Unlisted", "Private"]
end
end
