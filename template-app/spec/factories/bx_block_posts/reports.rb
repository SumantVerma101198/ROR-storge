FactoryBot.define do
  factory :bx_block_posts_report, class: 'BxBlockPosts::Report' do
    account {create(:account)}
    post { create(:post) }
    reason { 1 }
  end
end
