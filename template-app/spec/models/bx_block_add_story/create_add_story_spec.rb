require 'rails_helper'

RSpec.describe BxBlockAddStory::CreateAddStory, type: :model do

  describe "Association" do
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end
end
