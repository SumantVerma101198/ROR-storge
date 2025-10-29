module BxBlockChat
  class ChatMessage < BxBlockChat::ApplicationRecord
    self.table_name = :chat_messages
    belongs_to :chat, class_name: "BxBlockChat::Chat", optional: true
    belongs_to :account, class_name: "AccountBlock::Account"
    has_many_attached :attachments, dependent: :destroy

    validates :message, presence: true

    # after_create :send_push_notification
  end
end
