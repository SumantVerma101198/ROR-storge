module BxBlockChat
  class Chat < BxBlockChat::ApplicationRecord
    ActiveSupport.run_load_hooks(:chat, self)
    self.table_name = :chats

    chat_message = "BxBlockChat::ChatMessage"

    has_many :accounts_chats,
      class_name: "BxBlockChat::AccountsChatsBlock",
      dependent: :destroy
    has_many :accounts, through: :accounts_chats
    has_many :messages, class_name: chat_message, dependent: :destroy
    has_many :chat_messages, class_name: chat_message
    has_many :accouns, through: :chat_messages, class_name: "AccountBlock::Account"

    enum type: {single_user: 1, multiple_user: 2}
    has_one_attached :profile, dependent: :destroy
  end
end
