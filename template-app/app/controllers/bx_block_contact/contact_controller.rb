module BxBlockContact
  class ContactController < ApplicationController

    def index
      all_feedback = BxBlockContact::Contact.all
      render json: BxBlockContact::ContactSerializer.new(all_feedback).serializable_hash, status: :ok
    end

    def show
      feedback = BxBlockContact::Contact.find_by(id: params[:id])
      render json: BxBlockContact::ContactSerializer.new(feedback).serializable_hash, status: :ok
    end

    def create
      feedback = BxBlockContact::Contact.new(contact_params)

      if feedback.save
        render json: BxBlockContact::ContactSerializer.new(feedback).serializable_hash, status: :created
      else
        render json: { error: contact.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      feedback = BxBlockContact::Contact.find(params[:id])
      if feedback.update(contact_params)
        render json: { message:  'Feedback succesfully updated'}
      else
        render json: { message:  'Feedback not updated'}
      end
    end

    def destroy
      feedback = BxBlockContact::Contact.find_by(id: params[:id])
      feedback.destroy
      render json: { message:  'Feedback succesfully deleted'}
    end

    private

    def contact_params
      params.require(:data)
            .require(:attributes)
            .permit(:full_name, :email, :contact_number, :subject, :details)
    end
  end
end
