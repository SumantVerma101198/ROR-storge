module BxBlockTermsAndConditions
  class TermsAndConditionsController < ApplicationController
    skip_before_action :validate_json_web_token

    def index
      term_and_conditions = TermsAndCondition.last
      if term_and_conditions.present?
        render json: { terms_and_condition: term_and_conditions, message: 'Terms and Conditions Fetched Successfully' }, status: 200
      else
        render json: { message: 'No data found!' }, status: 404
      end
    end
  end
end