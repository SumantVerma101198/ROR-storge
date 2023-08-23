FactoryBot.define do
  factory :search_histories, class: 'BxBlockContentManagement::SearchHistory' do
    search_query { Faker::Lorem.words(number: 2).join(' ') }
    searched_at { Time.current }
  end
end