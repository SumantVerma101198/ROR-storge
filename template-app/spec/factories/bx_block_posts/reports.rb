FactoryBot.define do
  factory :report, class: 'BxBlockPosts::Report' do
    account {create(:account)}
    post { create(:post) }
    reason { 1 }
  end
end
