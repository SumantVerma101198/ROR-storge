FactoryBot.define do
    factory :groups, class: 'BxBlockGroups::Group' do
      name { Faker::Company.name }
      admin { true }
      muted { false }
    end
  end