FactoryBot.define do
  factory :create_add_story, class: 'BxBlockAddStory::CreateAddStory' do
    text { "MyText" }
    location { "MyString" }
    tags { "@mention" }
    account { create(:account) }
  end
end
