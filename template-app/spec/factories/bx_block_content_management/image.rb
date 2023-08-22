FactoryBot.define do
  factory :image, class: 'BxBlockContentManagement::Image' do
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    association :folder, factory: :folders
    labels {"image"}
  end
end
  