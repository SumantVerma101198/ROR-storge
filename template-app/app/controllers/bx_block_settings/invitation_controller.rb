module BxBlockSettings
	class InvitationController < ApplicationController
		before_action :load_invite, only: [:accept_invite, :reject_invite]
		before_action :current_user
		before_action :load_event, only: [:invite, :attending]

		def pending_events
           @invite = BxBlockSettings::Invitation.where(account_id: current_user.id, status: 0)
           if @invite.present?
           	render json: InvitationSerializer.new(
      		@invite,
          {params: {current_user: current_user}, meta: {invite_count: @invite.count}}
        ).serializable_hash, status: :ok
           else render json: {message: "no events"}, status: :not_found
           end
		end

		def my_events
           @invite = BxBlockSettings::Invitation.joins(event: :accounts).merge(BxBlockSettings::Event.not_deleted).where(account_id: current_user.id, status: 1).distinct
           if @invite.present?
           	render json: InvitationSerializer.new(
      		@invite,
          {params: {current_user: current_user}}
        ).serializable_hash, status: :ok
           else render json: {message: "no events"}, status: :not_found
           end
		end

		def accept_invite
			if @invite.status == "accept"
				render json: { message: "invite already accepted" }
			else
				if @invite.update(status: 1)
					notification = BxBlockNotifications::Notification.create!(
						headings: "Invite Accepted",
						contents: "User #{current_user.user_name} accepted your event invite.",created_by: current_user.id,
						account_id: @invite.event.account_id)
					render json: { message: "invite accepted" }, status: :ok
				else
					render json: { message: "failed" }, status: :unprocessable_entity
				end
				end
			end




		def reject_invite
			if @invite.status == "decline"
				render json: { message: "invite already accepted" }
			else
				if @invite.update(status: 2)
					notification = BxBlockNotifications::Notification.create!(
						headings: "Invite Rejected",
						contents: "User #{current_user.user_name} rejected your event invite.",created_by: current_user.id,
						account_id: @invite.event.account_id)
					render json: { message: "invite rejected" }, status: :ok
				else
					render json: { message: "failed" }, status: :unprocessable_entity
				end
				end
			end

		def attending
			@invite = BxBlockSettings::Invitation.new(event_id: @event.id)
			invited_account_ids = JSON.parse(params[:invited_account_ids]) rescue nil
			if invited_account_ids.present?
				invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
				@event.accounts << invited_accounts
				@invite.update(status: 1)
				render json:{message: "you are attending this event"}, status: :ok
			else
				render json:{message: "failed!"}, status: :unprocessable_entity
			end
		end


		def invite
			invited_account_ids = JSON.parse(params[:invited_account_ids]) rescue nil
			if invited_account_ids.present?
				invited_accounts = AccountBlock::Account.where(id: invited_account_ids)
				@event.accounts << invited_accounts
				render json: {message: "invited successfully"}, status: :ok
			else
				render json: {message: "failed!"}, status: :unprocessable_entity
			end
		end


		private

		def load_invite
			@invite = BxBlockSettings::Invitation.find_by(id: params[:id])
		end

		def load_event
			@event = BxBlockSettings::Event.find_by(id: params[:id])
		end


	end
end
