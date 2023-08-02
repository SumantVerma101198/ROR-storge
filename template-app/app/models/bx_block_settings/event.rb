module BxBlockSettings
	class Event < ApplicationRecord
	self.table_name = :bx_block_settings_events

	 belongs_to :account, class_name: 'AccountBlock::Account'
     has_many :invitations, class_name: 'BxBlockSettings::Invitation', foreign_key: 'event_id'
     has_many :accounts, class_name: 'AccountBlock::Account', through: :invitations

     
     enum category: ["social", "adoption", "fertilization"]

     enum privacy: ["friends", "community"]


    scope :not_deleted, -> { where(deleted: false) }

      attr_accessor :invited_account_ids

    after_create :send_notifications


    def send_notifications
    	byebug
      return unless invited_account_ids.present?

      invited_accounts = AccountBlock::Account.where(id: invited_account_ids)

      invited_accounts.each do |invited_account|
        BxBlockNotifications::Notification.create!(
          headings: "Event Invite",
          contents: "You have been invited to an event by #{current_user.user_name}.",
          created_by: current_user.id,
          account_id: invited_account.id
        )
      end
    end
  end
end
