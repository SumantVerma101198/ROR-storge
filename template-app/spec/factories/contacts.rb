require 'factory_bot'
FactoryBot.define do
  factory :contact, class: 'BxBlockContact::Contact' do
    full_name { Faker::Name.name }
    email { Faker::Internet.email }
    contact_number { "+91457823" }
    subject { "Chat Issue" }
    details { "There is a chat issue." }
  end
end
