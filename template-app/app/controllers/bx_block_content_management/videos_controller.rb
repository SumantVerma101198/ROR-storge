module BxBlockContentManagement
  class VideosController < ApplicationController
    before_action :set_video, only: %i[show update destroy move]

    def index
      videos = BxBlockContentManagement::Video.all
      render json: ::BxBlockContentManagement::VideoSerializer.new(videos).serializable_hash, status: :ok
    end

    def create
      video = Video.new(video_params)

      if params[:tag_list].present?
        params[:tag_list]&.split(' ')&.each do |tag|
          video.tag_list << tag
        end
      end

      render json: BxBlockContentManagement::VideoSerializer.new(video), status: :created if video.save
    end

    def show
      render json: ::BxBlockContentManagement::VideoSerializer.new(@video).serializable_hash, status: :ok
    end

    def update
      if @video.update(video_params)
        if params[:tag_list].present?
          tags_to_add = params[:tag_list].split(' ')
          @video.tag_list.add(tags_to_add)
          @video.save
        end
        render json: ::BxBlockContentManagement::VideoSerializer.new(@video).serializable_hash, status: :ok
      else
        render json: { errors: @video.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      if @video.present?
        @video.destroy
        render json: { message: 'video deleted successfully' }
      end
    end

    def move
      new_folder_id = params[:new_folder_id]
      if new_folder_id.present?
        new_folder = BxBlockContentManagement::Folder.find(new_folder_id)
        @video.update(folder: new_folder)
        render json: { message: 'video moved successfully ', video: @video }, status: :ok
      else
        render json: { errors: 'New folder ID is required' }, status: :unprocessable_entity
      end
    end

    def list_of_folder_and_video
      folders = BxBlockContentManagement::Folder.all
      videos = BxBlockContentManagement::Video.all

      combined_data = generate_combined_data(folders, videos)
      sorted_combined_data = combined_data.sort_by { |item| item[:data].created_at }.reverse
      render json: {
        message: 'List of folders and videos',
        combined_data: sorted_combined_data
      }, status: :ok
    end

    def share_video
      video = BxBlockContentManagement::Video.find_by(id: params[:id])
      account = AccountBlock::Account.find_by(id: params[:account_id])

      if video && account
        share = BxBlockContentManagement::Share.find_or_create_by(video: video, account: account)
        render json: { message: 'video shared with account.', share: share }, status: :ok
      else
        render json: { message: 'Invalid video or account.', share: nil }, status: :unprocessable_entity
      end
    end

    def search
      search_query = params[:q]
      if search_query.present?
        tag_list = search_query.split(' ')
        matching_tags = BxBlockContentManagement::Video.tagged_with(tag_list)

        combined_data = []

        matching_tags.each do |video|
          video_size = video.video.attached? ? (video.video.blob.byte_size.to_f / 1_000_000) : nil
          video_url = video.video.attached? ? Rails.application.routes.url_helpers.rails_blob_path(video.video, only_path: true) : nil

          combined_data << { type: 'video', data: video, video_size: video_size, video_url: video_url }
        end

        if combined_data.empty?
          render json: { message: "No matching videos found for tags '#{tag_list.join(', ')}'.", combined_data: [] },
                 status: :ok
        else
          BxBlockContentManagement::SearchHistory.find_or_create_by(search_query: tag_list, searched_at: Time.now)
          sorted_combined_data = combined_data.sort_by { |item| item[:data].created_at }.reverse
          render json: { message: "Search results for tags '#{tag_list.join(', ')}'", combined_data: sorted_combined_data },
                 status: :ok
        end
      else
        render json: { message: 'Search query is required.', combined_data: [] }, status: :unprocessable_entity
      end
    end

    def recent_tag_searches
      recent_search_queries = SearchHistory.order(searched_at: :desc).limit(10).pluck(:search_query).map do |query|
        JSON.parse(query)
      end

      render json: { message: 'recent searched records', recent_searches: recent_search_queries }, status: :ok
    end

    private

    def generate_combined_data(folders, videos)
      combined_data = []
      combined_data.concat(folders.map { |folder| { type: 'folder', data: folder } }) if folders.present?
      if videos.present?
        videos.each do |video|
          video_size = video.video.attached? ? (video.video.blob.byte_size.to_f / 1_000_000) : nil
         
          video_url = video.video.attached? ? Rails.application.routes.url_helpers.rails_blob_path(video.video, only_path: true) : nil
          combined_data << { type: 'video', data: video, video_size: video_size, video_url: video_url }
        end
      end
      combined_data
    end

    def set_video
      @video = BxBlockContentManagement::Video.find_by(id: params[:id])

      unless @video
        render json: { message: 'video not found' }, status: :not_found
        nil
      end
    end

    def video_params
      params.require(:video).permit(:video, :title, :description, :folder_id, tag_list: [])
    end
  end
end
