FactoryBot.define do
    factory :group_invitations, class: 'BxBlockGroups::Invitation' do
      account { create(:accounts) }
      group { create(:groups) }
      status { nil }
    end
  end
  