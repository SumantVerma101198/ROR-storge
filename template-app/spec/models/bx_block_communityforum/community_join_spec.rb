require 'rails_helper'

RSpec.describe BxBlockCommunityforum::CommunityJoin, type: :model do

  describe 'Associations' do
    it { should belong_to(:community_forum).class_name('BxBlockCommunityforum::CommunityForum').with_foreign_key(:community_forum_id) }
    it { should belong_to(:account).class_name('AccountBlock::Account').with_foreign_key(:account_id) }
  end

  describe 'Validations' do
    it { should validate_uniqueness_of(:community_forum_id).scoped_to(:account_id) }
  end
end