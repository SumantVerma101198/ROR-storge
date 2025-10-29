module BxBlockContentManagement
	class AudioController < ApplicationController
     before_action :current_user
     before_action :set_audio, only: %i[move destroy update show]
      def create
      	@content = Audio.new(content_image_params)
      	labels = params[:labels].split(" ").map(&:strip)
        @content.labels = labels
      	if @content.save
      		render json: {message: "created successfully"}, status: :created
      	else
      		render json: {errors: format_activerecord_errors(@content.errors)},status: :unprocessable_entity
      	end
      end

      def index
      	@content = Audio.all
      	render json: AudioSerializer.new(@content,
          meta: {success: true, message: "Image document details."}
        ).serializable_hash, status: :ok
      end

      def destroy
      # @content = Audio.find_by(id: params[:id])
      unless @audio.present?
        return render json: {
          errors: [
            {message: "Image document does not exist."}
          ]
        }, status: :unprocessable_entity
      end

      if @audio.destroy
        render json: {message: "image document deleted."}, status: :ok
      else
        render json: {errors: format_activerecord_errors(@audio.errors)},
          status: :unprocessable_entity
      end
    end

    def show 
      # @content = Audio.find_by(id: params[:id])
      if @audio.present?
      	render json: AudioSerializer.new(@audio,
          meta: {success: true, message: "Image document"}
        ).serializable_hash, status: :ok
      else render json: {message: "image document not found"}
      end
    end

    def update
      # @content = Audio.find_by(id: params[:id])
      unless @audio.present?
      	return render json: {
      		errors: [
      			{ message: "Audio content does not exist." }]}, status: :unprocessable_entity
      		end
      	if params[:labels].present?
      	  labels = params[:labels].split(" ").map(&:strip)
      	  @audio.labels = labels
      	end

      	if @audio.update(content_image_params)
          render json: AudioSerializer.new(@audio,
          	meta: {success: true, message: "Audio content updated."}).serializable_hash, status: :ok
      else
      	render json: { errors: format_activerecord_errors(@audio.errors)},
           status: :unprocessable_entity
           end
       end


      def search
      	if params[:labels].present?
      		labels = params[:labels]  
      		labels_array = labels.split(",").map(&:strip) 
      		@images = Audio.where("labels @> ARRAY[?]::varchar[]", labels_array) rescue nil
      		render json: AudioSerializer.new(@images,
          meta: {success: true, message: "Image details."}
        ).serializable_hash, status: :ok
      	else
      		render json: {message: "labels not found"}
      	end
      end

      def move
      new_folder_id = params[:new_folder_id]
      if new_folder_id.present?
        new_folder = BxBlockContentManagement::Folder.find(new_folder_id)
        @audio.update(folder: new_folder)
        render json: { message: 'audio moved successfully ', audio: @audio }, status: :ok
      else
        render json: { errors: 'New folder ID is required' }, status: :unprocessable_entity
      end
    end

      private
      def content_image_params
      	params.permit(:title, :description, :folder_id, labels: [])
      end

      def set_audio
      @audio = BxBlockContentManagement::Audio.find_by(id: params[:id])

      unless @audio
        render json: { message: 'video not found' }, status: :not_found
        nil
      end
    end
	end
end
