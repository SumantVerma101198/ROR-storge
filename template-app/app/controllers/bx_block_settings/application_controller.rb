module BxBlockSettings
   class ApplicationController < BuilderBase::ApplicationController
   include BuilderJsonWebToken::JsonWebTokenValidation

    before_action :validate_json_web_token

    private

    def current_user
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
