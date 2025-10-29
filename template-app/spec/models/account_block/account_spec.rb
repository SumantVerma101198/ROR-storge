require 'rails_helper'

RSpec.describe AccountBlock::Account, type: :model do

  describe "Association" do
    it { should have_one(:blacklist_user).class_name('AccountBlock::BlackListUser') }
    it { should have_many(:messages).class_name('BxBlockChat::ChatMessage') }
  end
end