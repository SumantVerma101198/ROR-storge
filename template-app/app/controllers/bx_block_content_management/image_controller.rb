module BxBlockContentManagement
	class ImageController < ApplicationController
	 before_action :current_user
      def create
      	@content = Image.new(content_image_params)
      	labels = params[:labels].split(" ").map(&:strip)
        @content.labels = labels
      	if @content.save
      		render json: {message: "created successfully"}, status: :created
      	else
      		render json: {errors: format_activerecord_errors(@content.errors)},status: :unprocessable_entity
      	end
      end

      def index
      	@content = Image.all
      	render json: ImageSerializer.new(@content,
          meta: {success: true, message: "Image document details."}
        ).serializable_hash, status: :ok
      end

      def destroy
      @content = Image.find_by(id: params[:id])
      unless @content.present?
        return render json: {
          errors: [
            {message: "Image document does not exist."}
          ]
        }, status: :unprocessable_entity
      end

      if @content.destroy
        render json: {message: "image document deleted."}, status: :ok
      else
        render json: {errors: format_activerecord_errors(@content.errors)},
          status: :unprocessable_entity
      end
    end

    def show 
      @content = Image.find_by(id: params[:id])
      if @content.present?
      	render json: ImageSerializer.new(@content,
          meta: {success: true, message: "Image document"}
        ).serializable_hash, status: :ok
      else render json: {message: "image document not found"}
      end
    end

    def update
      @content = Image.find_by(id: params[:id])
      unless @content.present?
        return render json: {
          errors: [
            { message: "Image content does not exist." }]}, status: :unprocessable_entity
          end
        if params[:labels].present?
          labels = params[:labels].split(" ").map(&:strip)
          @content.labels = labels
        end

        if @content.update(content_image_params)
          render json: ImageSerializer.new(@content,
            meta: {success: true, message: "Audio content updated."}).serializable_hash, status: :ok
      else
        render json: { errors: format_activerecord_errors(@content.errors)}, status: :unprocessable_entity
           end
       end


      def search
      	if params[:labels].present?
      		labels = params[:labels]  
      		labels_array = labels.split(",").map(&:strip) 
      		@images = Image.where("labels @> ARRAY[?]::varchar[]", labels_array) rescue nil
      		render json: ImageSerializer.new(@images,
          meta: {success: true, message: "Image details."}
        ).serializable_hash, status: :ok
      	else
      		render json: {message: "labels not found"}
      	end
      end

      private
      def content_image_params
      	params.permit(:title, :description, :folder_id, labels: [])
      end
  end
end
