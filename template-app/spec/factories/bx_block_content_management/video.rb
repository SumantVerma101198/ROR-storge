FactoryBot.define do
  factory :videos, class: 'BxBlockContentManagement::Video' do
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    association :folder, factory: :folders
  end
end