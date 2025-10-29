 FactoryBot.define do
  factory :notification,  class: BxBlockNotifications::Notification do
  	headings {"has like your POST"}
  	contents {"BxBlockPosts::Post"}
    created_by {FactoryBot.create(:account).id}
    account_id {FactoryBot.create(:account).id}
  end
end   
    