require 'rails_helper'
require 'spec_helper'

RSpec.describe Admin::ContactUsController, type: :controller do
  render_views
  before(:each) do
    @admin = AdminUser.create(email:"admin@example.com", password: "123456")
    @admin.save
    @user = FactoryBot.create(:account)
    sign_in @admin
    @feedback = BxBlockContact::Contact.create(account_id: @user.id, email: Faker::Internet.email, full_name: Faker::Name.name, contact_number: "+91 934 545 342 2", subject: "Regarding post", details: "Post is not getting created.")
  end

  describe '#index' do
    it 'will return all the feedbacks' do
      get :index , params: { id: @feedback.id }
      expect(response).to  have_http_status(200)
    end
  end
end