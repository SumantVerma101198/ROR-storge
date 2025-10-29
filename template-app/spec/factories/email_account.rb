require 'factory_bot'
FactoryBot.define do
  factory :account, class: 'AccountBlock::Account' do
    user_name { Faker::Internet.username }
    email {Faker::Internet.email}
    full_phone_number {"919876543210"}
    password {"Ram@123"}
    activated {true}
    terms_and_condition {true}
    is_private {true}
  end

  factory :account_1, class: 'AccountBlock::Account' do
    user_name { Faker::Internet.username }
    email {Faker::Internet.email}
    full_phone_number {"919876543211"}
    password {"John@123"}
    activated {true}
    terms_and_condition {true}
    is_private {true}
  end

  factory :email_account, class: 'AccountBlock::EmailAccount' do
    user_name { Faker::Internet.username }
    email {Faker::Internet.email}
    full_phone_number {"919876543210"}
    password {"John@123"}
    activated {true}
    terms_and_condition {true}
    is_private {true}
  end
end