FactoryBot.define do
  factory :chat_message, class: 'BxBlockChat::ChatMessage' do
    message { "This is message" }
    is_mark_read { false }
    chat { create(:chat_room) }
    account { create(:account) }
  end
end
