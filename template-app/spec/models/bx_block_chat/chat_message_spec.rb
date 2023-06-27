require 'rails_helper'

RSpec.describe BxBlockChat::ChatMessage, type: :model do

  describe 'associations' do
    it { should belong_to(:chat).class_name('BxBlockChat::Chat').optional(true) }
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end

  describe 'validations' do
    it { should validate_presence_of(:message) }
  end
end