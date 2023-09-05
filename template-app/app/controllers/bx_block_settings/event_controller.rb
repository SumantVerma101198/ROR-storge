module BxBlockSettings
	class EventController < ApplicationController
		before_action :load_event, only: [:show, :destroy, :update]
	 def create
      @event = Event.new(event_params)
      invited_account_ids = JSON.parse(params[:invited_account_ids]) rescue nil
      	# invited_account_ids << current_user.id
        @event.account_id = current_user.id
      if invited_account_ids.present?
      	invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
      end
      labels = params[:labels].split(" ").map(&:strip)
      @event.labels = labels
      if @event.save
      	@event.accounts << invited_accounts
      	@event.invitations.where(account_id: current_user.id).update_all(status: 1)
        event = @event
        @event.send_notifications(invited_account_ids, event)
      	render json: EventSerializer.new(
      		@event,
          {params: {current_user: current_user}, meta: {message: "Event created successfully."}}
        ).serializable_hash, status: :created
      else
      	render json: {message: "failed"}, status: :unprocessable_entity
      end
  end

  def show
  	if @event.present?
  		render json: EventSerializer.new(
      		@event,
          {params: {current_user: current_user}, meta:{attending_count: @event.accounts.uniq.count}}
        ).serializable_hash, status: :ok
      else
      	render json: {message: "Event not found"}, status: :unprocessable_entity
      end
  end

  def update
  	if @event.present?
  		@event.update(event_params)
  		render json: EventSerializer.new(
      		@event,
          {params: {current_user: current_user}, meta: {message: "Event updated successfully."}}
        ).serializable_hash, status: :ok
      else
      	render json: {message: "failed"}, status: :unprocessable_entity
      end
  end

  def destroy
  	if @event.present?
  		@event.destroy
  		render json: {message: "event deleted successfully"}
  	else
  		render json: {message: "event not found"}, status: :unprocessable_entity
  	end
  end

  def recomended_events
  	@events = BxBlockSettings::Event.where(location: current_user.location).order(created_at: :desc) rescue nil
  	if @events.present?
      	render json: EventSerializer.new(
      		@events,
          {params: {current_user: current_user}, meta: {message: "Event listed successfully."}}
        ).serializable_hash, status: :ok
      else
      	render json: {message: "failed"}, status: :unprocessable_entity
      end
  end

  
    def search_accounts
      query = params[:query]
      accounts = AccountBlock::Account.where('first_name LIKE :query OR last_name LIKE :query', query: "%#{query}%")
      render json: { accounts: accounts }
    end


  private

  def event_params
    params.permit(:name, :category, :privacy, :location, :start_time, :details, :start_date, :link, labels: [])
  end

  def load_event
  	@event = BxBlockSettings::Event.find_by(id: params[:id])
	end
end
end
