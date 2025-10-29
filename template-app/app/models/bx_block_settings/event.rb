module BxBlockSettings
	class Event < ApplicationRecord
	self.table_name = :bx_block_settings_events

	 belongs_to :account, class_name: 'AccountBlock::Account'
     has_many :invitations, class_name: 'BxBlockSettings::Invitation', foreign_key: 'event_id'
     has_many :accounts, class_name: 'AccountBlock::Account', through: :invitations

     
     enum category: ["social", "adoption", "fertilization"]

     enum privacy: ["friends", "community"]


    scope :not_deleted, -> { where(deleted: false) }



    def send_notifications(invited_account_ids, event)
      return unless invited_account_ids.present?
      invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
      invited_accounts.each do |invited_account|
        BxBlockNotifications::Notification.create!(
          headings: "Event Invite",
          contents: "You have been invited to #{event.name} event by #{event.account.user_name}.",
          created_by: event.account_id,
          account_id: invited_account.id
        )
      end
    end

    validate :validate_labels_count
    validate :validate_unique_labels

    private

    def validate_labels_count
      errors.add(:labels, 'cannot exceed 10') if labels.size > 10
    end

    def validate_unique_labels
      errors.add(:labels, 'must be unique') if labels.uniq.size != labels.size
    end
  end
end
