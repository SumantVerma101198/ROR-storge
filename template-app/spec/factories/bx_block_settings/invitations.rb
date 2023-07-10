FactoryBot.define do
  factory :invitation, class: 'BxBlockSettings::Invitation' do
    event { create(:event) }
    account { create(:account) }
    status {0}
  end
end
