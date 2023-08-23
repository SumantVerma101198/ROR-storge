FactoryBot.define do
  factory :event, class: 'BxBlockSettings::Event' do
  	name {"my event"}
  	location { "Banglore" }
  	category {0}
  	start_time {"09:30 AM"}
  	account_id {FactoryBot.create(:account).id}
  	labels {"image"}
  end
end
