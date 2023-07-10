require 'rails_helper'

RSpec.describe BxBlockCommunityforum::CommunityForum, type: :model do

  describe "Associations" do
    it { should have_many(:community_forum_posts).class_name('BxBlockCommunityforum::CommunityForumPost').dependent(:destroy) }
    it { should have_many(:posts).through(:community_forum_posts).class_name('BxBlockPosts::Post').dependent(:destroy) }
    it { should belong_to(:admin).class_name('AccountBlock::Account').with_foreign_key(:account_id) }
    it { should have_many(:join_requests).with_foreign_key(:community_forum_id).class_name('BxBlockCommunityforum::CommunityJoin').dependent(:destroy) }
    it { should have_many(:account_blocks).with_foreign_key(:community_forum_id).class_name('BxBlockCommunityforum::CommunityBlock').dependent(:destroy) }
    it { should have_many(:blocked_accounts).through(:account_blocks).source(:account) }
  end

  describe "Validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:profile_pic) }
    it { should validate_presence_of(:cover_pic) }
    it { should validate_presence_of(:description) }
    it { should_not allow_value(nil).for(:name) }
    it { should_not allow_value("").for(:name) }
    it { should_not allow_value(nil).for(:profile_pic) }
    it { should_not allow_value(nil).for(:cover_pic) }
    it { should_not allow_value(nil).for(:description) }
    it { should_not allow_value("").for(:description) }
  end
end