FactoryBot.define do
  factory :chat_room, class: 'BxBlockChat::Chats' do
    name { "Placement Group" }
    chat_type { 1 }
  end
end
