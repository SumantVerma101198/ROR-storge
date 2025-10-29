FactoryBot.define do
  factory :documents, class: 'BxBlockContentManagement::Document' do
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    association :folder, factory: :folders
  end
end
  