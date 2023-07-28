require 'rails_helper'

RSpec.describe BxBlockContact::Contact, type: :model do

  describe "Association" do
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end

  describe "Validation" do
    it { should allow_value("+1234567890").for(:contact_number) }
    it { should_not allow_value("abc").for(:contact_number) }
    it { should_not allow_value("123-456").for(:contact_number) }
    it { should_not allow_value("12a34").for(:contact_number) }
    it { should_not allow_value("+12345678912355").for(:contact_number) }
  end
end