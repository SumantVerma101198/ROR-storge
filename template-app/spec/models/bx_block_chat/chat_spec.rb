require 'rails_helper'

RSpec.describe BxBlockChat::Chat, type: :model do

  describe "Association" do
    it { should have_many(:accounts_chats).class_name('BxBlockChat::AccountsChatsBlock').dependent(:destroy) }
    it { should have_many(:accounts).through(:accounts_chats) }
    it { should have_many(:messages).class_name('BxBlockChat::ChatMessage').dependent(:destroy) }
  end
end