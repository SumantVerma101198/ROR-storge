module BxBlockContentManagement
  class FoldersController < ApplicationController
    before_action :set_folder, only: %i[show update destroy hide unhide]

    def index
      @folders = BxBlockContentManagement::Folder.visible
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

    def hide
      if @folder.update(hidden: true)
        render json: { message: 'Folder hidden successfully', folder: @folder }
      else
        render json: { errors: @folder.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def unhide
      if @folder.update(hidden: false)
        render json: { message: 'Folder unhidden successfully', folder: @folder }
      else
        render json: { errors: @folder.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def set_folder
      @folder = BxBlockContentManagement::Folder.find_by(id: params[:id])

      unless @folder
        render json: { message: 'folder not found' }, status: :not_found
        return
      end
    end

    def folder_params
      params.require(:folder).permit(:name, :parent_folder_id)
    end
  end
end
