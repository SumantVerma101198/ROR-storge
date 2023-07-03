require 'rails_helper'

RSpec.describe BxBlockChat::AccountsChatsBlock, type: :model do

  describe 'associations' do
    it { should belong_to(:chat).class_name('BxBlockChat::Chat') }
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end
end