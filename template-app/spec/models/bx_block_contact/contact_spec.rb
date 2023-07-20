require 'rails_helper'

RSpec.describe BxBlockContact::Contact, type: :model do

  describe "Association" do
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end

  describe "Validation" do
    it { should validate_length_of(:contact_number).is_at_most(12) }
  end
end