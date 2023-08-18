module BxBlockContentManagement
  class FoldersController < ApplicationController
    before_action :set_folder, only: %i[show update destroy]

    def index
      @folders = BxBlockContentManagement::Folder.all
      render json: ::BxBlockContentManagement::FolderSerializer.new(@folders).serializable_hash, status: :ok
    end

    def create
      folder = Folder.new(folder_params)

      if folder.save
        render json: folder, status: :created
      else
        render json: { errors: folder.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @folder.update(folder_params)
        render json: { message: 'folder updated successfully ', folder: @folder }
      else
        render json: { errors: @folder.errors.full_messages }, status: :unprocessable_entity
      end
    end
    
    def show
      render json: ::BxBlockContentManagement::FolderSerializer.new(@folder).serializable_hash, status: :ok
    end

    def destroy
      if @folder.present?
        @folder.destroy
        render json: { message: 'Folder deleted successfully' }
      end
    end

    private

    def set_folder
      @folder = BxBlockContentManagement::Folder.find(params[:id])
    end

    def folder_params
      params.require(:folder).permit(:name, :parent_folder_id)
    end
  end
end
