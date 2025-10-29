require 'rails_helper'

RSpec.describe BxBlockTermsAndConditions::TermsAndConditionsController, type: :controller do

  describe '#index' do
    context 'terms and condition' do
      it 'terms and conditions data' do
        terms_and_condition = term_and_conditions = BxBlockTermsAndConditions::TermsAndCondition.create(description: "Terms and conditions")
        post :index
        expect(response).to have_http_status :ok
      end
    end
  end
end
