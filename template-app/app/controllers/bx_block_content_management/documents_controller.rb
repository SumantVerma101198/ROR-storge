module BxBlockContentManagement
  class DocumentsController < ApplicationController
    before_action :set_document, only: %i[show update destroy move hide unhide]

    def index
      documents = BxBlockContentManagement::Document.visible
      render json: ::BxBlockContentManagement::DocumentSerializer.new(documents).serializable_hash, status: :ok
    end

    def create
      document = Document.new(document_params)

      if params[:tag_list].present?
        params[:tag_list]&.split(' ')&.each do |tag|
          document.tag_list << tag
        end
      end

      if document.save
        render json: BxBlockContentManagement::DocumentSerializer.new(document), status: :created
      end
    end

    def show
      render json: ::BxBlockContentManagement::DocumentSerializer.new(@document).serializable_hash, status: :ok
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

    def hide
      @document.update(hidden: true)
      render json: { message: 'Document hidden successfully', document: @document }
    end

    def unhide
      @document.update(hidden: false)
      render json: { message: 'Document unhidden successfully', document: @document }
    end

    def list_of_folder_and_document
      folders = BxBlockContentManagement::Folder.visible
      documents = BxBlockContentManagement::Document.visible
    
      combined_data = generate_combined_data(folders, documents)
      sorted_combined_data = sort_combined_data(combined_data)
    
      render json: {
        message: "List of folders and documents (sorted by #{params[:sort_by]})",
        combined_data: sorted_combined_data
      }, status: :ok
    end
    

    def search
      search_query = params[:q]

      if search_query.present?
        tag_list = search_query.split(' ')
        matching_tags = BxBlockContentManagement::Document.tagged_with(tag_list)

        combined_data = []

        matching_tags.each do |document|
          file_size = document.file.attached? ? (document.file.blob.byte_size.to_f / 1000000) : nil
          document_url = document.file.attached? ? Rails.application.routes.url_helpers.rails_blob_path(document.file, only_path: true) : nil

          combined_data << { type: 'document', data: document, file_size: file_size, document_url: document_url }
        end

        if combined_data.empty?
          render json: { message: "No matching documents found for tags '#{tag_list.join(', ')}'.", combined_data: [] },
                 status: :ok
        else
          BxBlockContentManagement::SearchHistory.find_or_create_by(search_query: tag_list, searched_at: Time.now)
          sorted_combined_data = combined_data.sort_by { |item| item[:data].created_at }.reverse
          render json: { message: "Search results for tags '#{tag_list.join(', ')}'", combined_data: sorted_combined_data },status: :ok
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
    


    def share_document
      document = BxBlockContentManagement::Document.find_by(id: params[:id])
      account = AccountBlock::Account.find_by(id: params[:account_id])

      if document && account
        share = BxBlockContentManagement::Share.find_or_create_by(document: document, account: account)
        render json: { message: 'Document shared with account.', share: share }, status: :ok
      else
        render json: { message: 'Invalid document or account.', share: nil }, status: :unprocessable_entity
      end
    end

    private

    def generate_combined_data(folders, documents)
      combined_data = []
    
      combined_data.concat(folders.map { |folder| { type: 'folder', data: folder } }) if folders.present?
    if documents.present?
      documents.each do |document|
        file_size = document.file.attached? ? (document.file.blob.byte_size.to_f / 1000000) : nil
        document_url = document.file.attached? ? Rails.application.routes.url_helpers.rails_blob_path(document.file, only_path: true) : nil
    
        combined_data << { type: 'document', data: document, file_size: file_size, document_url: document_url }
      end
    end
    
      combined_data
    end
    
    def sort_combined_data(combined_data)
      sorting_key = params[:sort_by]
    
      case sorting_key
      when 'oldest'
        combined_data.sort_by { |item| item[:data].created_at }
      when 'az'
        combined_data.sort_by { |item| item[:type] == 'folder' ? item[:data].name.downcase : item[:data].title.downcase }
      when 'folders'
        combined_data.sort_by { |item| [item[:type] == 'folder' ? 0 : 1, item[:data].created_at] }
      else
        combined_data.sort_by { |item| item[:data].created_at }.reverse
      end
    end

    def set_document
      @document = BxBlockContentManagement::Document.find_by(id: params[:id])
      
      unless @document
        render json: { message: 'Document not found' }, status: :not_found
        return
      end
    end    

    def document_params
      params.require(:document).permit(:file, :title, :description, :folder_id, :hidden, tag_list: [])
    end
  end
end
