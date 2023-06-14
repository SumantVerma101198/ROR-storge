require 'factory_bot'
FactoryBot.define do
  factory :post, class: 'BxBlockPosts::Post' do
    body { "This is body" }
    mention { "@mention" }
    account {create(:account)}
  end
end
