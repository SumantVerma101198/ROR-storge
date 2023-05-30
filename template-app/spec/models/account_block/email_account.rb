require 'rails_helper'

RSpec.describe AccountBlock::EmailAccount, type: :model do

  describe "Validation" do
    it { should validate_presence_of(:email) }
  end
end