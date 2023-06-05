module BxBlockSettings
  class SettingsController < ApplicationController
 
    before_action :load_user, :current_user
    

    def index
      settings = Setting.all
      render json: { settings: settings, message: 'Successfully loaded' }
    end

    def password
      if @user.authenticate(setting_params[:current_password])
        @user.update(password: setting_params[:new_password], password_confirmation: setting_params[:confirm_password])
        render json: { message: 'password updated successfully'}, status: :ok
      else
        render json: { message: 'please check your current password'}
      end
    end

    def deactivate
     if @user.activated == true
       if @user.update(activated: false)
        render json: { message: 'account deactivated successfully'}, status: :ok
      else
        render json: { message: 'account not found'}
      end
    else
    	@user.update(activated: true)
   	    render json: {message: 'account activated successfully'}
    end
   end

    def load_user
      @user = AccountBlock::Account.find_by(id: current_user.id)
    end

    private

    def setting_params
    	params.permit(:current_password, :new_password, :confirm_password)
    end
  end
end
