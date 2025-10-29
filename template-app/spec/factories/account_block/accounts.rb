FactoryBot.define do
  factory :accounts, class: 'AccountBlock::Account' do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    email { Faker::Internet.free_email }
    password { 'Test@123' }
    terms_and_condition { true }
    is_private { true }
    user_name { Faker::Internet.username }
  end
end
