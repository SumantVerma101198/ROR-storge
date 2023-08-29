FactoryBot.define do
  factory :audio, class: 'BxBlockContentManagement::Audio' do
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    association :folder, factory: :folders
    labels {"audio"}
  end
end
  