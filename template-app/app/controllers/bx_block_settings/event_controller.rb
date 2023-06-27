module BxBlockSettings
	class EventController < ApplicationController
	 def create
      @event = Event.new(event_params)
      invited_account_ids = JSON.parse(params[:invited_account_ids]) rescue nil
      	invited_account_ids << current_user.id
      if invited_account_ids.present?
      	invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
      end
      if @event.save
      	@event.accounts << invited_accounts
      	render json: {message: "Event created successfully."}
      else
      	render json: {message: "failed"}, status: :unprocessable_entity
      end
  end

  private

  def event_params
    params.permit(:name, :category, :privacy, :location, :start_time, :details, :start_date)
  end
	end
end
