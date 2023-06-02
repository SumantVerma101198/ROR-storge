module BxBlockSettings
  class ApplicationController < BuilderBase::ApplicationController
    # protect_from_forgery with: :exception
    include BuilderJsonWebToken::JsonWebTokenValidation
    #before_action :validate_json_web_token

    def self.current_user
    	byebug
      begin
        return if @token.blank?
        @current_user = AccountBlock::Account.find(@token.id)
      rescue ActiveRecord::RecordNotFound => e
        return render json: {errors: [
            {message: 'Please login again.'},
        ]}, status: :unprocessable_entity
      end
    end
  end
end
