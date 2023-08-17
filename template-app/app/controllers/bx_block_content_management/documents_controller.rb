module BxBlockContentManagement
  class DocumentsController < ApplicationController
    before_action :set_document, only: %i[update destroy move]

    def index
      documents = BxBlockContentManagement::Document.all
      render json: ::BxBlockContentManagement::DocumentSerializer.new(documents).serializable_hash, status: :ok
    end

    def create
      document = Document.new(document_params)

      if document.save
        render json: BxBlockContentManagement::DocumentSerializer.new(document), status: :created
      else
        render json: { errors: document.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @document.update(document_params)
        render json: { message: 'Document updated sucessfully', document: @document }
      else
        render json: { errors: @document.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      if @document.present?
        @document.destroy
        render json: { message: 'Document deleted successfully' }
      end
    end

    def move
      new_folder_id = params[:new_folder_id]
      if new_folder_id.present?
        new_folder = BxBlockContentManagement::Folder.find(new_folder_id)
        @document.update(folder: new_folder)
        render json: { message: 'document moved successfully ', document: @document }, status: :ok
      else
        render json: { errors: 'New folder ID is required' }, status: :unprocessable_entity
      end
    end

    private

    def set_document
      @document = BxBlockContentManagement::Document.find(params[:id])
    end

    def document_params
      params.require(:document).permit(:file, :title, :description, :folder_id)
    end
  end
end
