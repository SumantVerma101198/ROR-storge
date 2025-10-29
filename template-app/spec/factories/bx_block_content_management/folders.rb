FactoryBot.define do
  factory :folders, class: 'BxBlockContentManagement::Folder' do
    name { Faker::Lorem.word }
    parent_folder_id { nil }
  end
end