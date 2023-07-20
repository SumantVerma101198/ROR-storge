module BxBlockContact
  class ContactController < ApplicationController

    include BuilderJsonWebToken::JsonWebTokenValidation
    before_action :validate_json_web_token, only: [:create, :update, :destroy]

    def index
      all_feedback = BxBlockContact::Contact.all
      render json: BxBlockContact::ContactSerializer.new(all_feedback).serializable_hash, status: :ok
    end

    def show
      feedback = BxBlockContact::Contact.find_by(id: params[:id])
      if feedback.present?
        render json: BxBlockContact::ContactSerializer.new(feedback).serializable_hash, status: :ok
      else
        render json: { message: "Particular feedback is not there" }
      end
    end

    def create
      feedback = current_user.contacts.new(contact_params)
      if feedback.save
        render json: BxBlockContact::ContactSerializer.new(feedback).serializable_hash, status: :created
      else
        render json: { error: feedback.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      feedback = current_user.contacts.find(params[:id])
      if feedback.update(contact_params)
        render json: { message:  'Feedback succesfully updated'}
      else
        render json: { message:  'Feedback not updated'}
      end
    end

    def destroy
      feedback = current_user.contacts.find(params[:id])
      if feedback.present?
        feedback.destroy
        render json: { message:  'Feedback succesfully deleted'}
      else
        render json: { message:  'Feedback is not present'}
      end
    end

    private

    def contact_params
      params.require(:data)
            .require(:attributes)
            .permit(:full_name, :email, :contact_number, :subject, :details)
    end

    def current_user
      @current_user = AccountBlock::Account.find(@token.id)
    rescue ActiveRecord::RecordNotFound
      render json: {errors: [
        {message: "Please login again."}
      ]}, status: :unprocessable_entity
    end
  end
end
