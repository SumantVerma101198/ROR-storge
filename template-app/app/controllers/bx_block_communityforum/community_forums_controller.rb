module BxBlockCommunityforum
  class CommunityForumsController < ApplicationController
    before_action :load_community, only: [:show, :update, :destroy, :settings, :taggings]

    def create
      community = CommunityForum.new(community_params.merge(account_id: current_user.id))
      if community.save
        community.join_requests.create(account_id: @current_user.id, followed: true)
        render json: CommunityForumSerializer.new(community, { params: { current_user: current_user } }).serializable_hash,
               status: :created
      else
        render json: ErrorSerializer.new(community).serializable_hash, status: :unprocessable_entity
      end
    end

    def index
      communities = CommunityForum.all
      joined_communities = current_user.community_forums
      my_communities = current_user.my_communities
      unless params[:search].blank?
        communities = communities.search_by(params[:search])
        joined_communities = joined_communities.search_by(params[:search])
        my_communities = my_communities.search_by(params[:search])
      end

      communities_data = Kaminari.paginate_array(
        my_communities + (joined_communities - my_communities) + (communities - joined_communities)
      ).page(index_params[:page]).per(index_params[:per_page])

      render json: {
        communities: CommunityForumSerializer.new(
          communities_data, { params: { current_user: current_user } }
        ).serializable_hash
      }, status: :ok
    end

    def show
      return render json: { message: 'Community does not exist' }, status: :not_found if @community.nil?
      render json: CommunityForumSerializer.new(
        @community, { params: { current_user: current_user } }
      ).serializable_hash, status: :ok
    end

    def update
      return render json: { message: 'Community does not exist' }, status: :not_found if @community.nil?
      if @community.admin?(current_user)
        if @community.update(community_params)
          return render json: CommunityForumSerializer.new(
            @community, { params: { current_user: current_user } }
          ).serializable_hash, status: :ok
        end
      else
        @community.errors.add :community, "Only admin can edit the community"
      end

      render json: ErrorSerializer.new(@community).serializable_hash, status: :unprocessable_entity
    end

    def destroy
      return render json: { message: 'Community does not exist' }, status: :not_found if @community.nil?
      if @community.admin?(current_user)
        if @community.destroy
          return render json: { message: 'Community removed' }, status: :ok
        end
      else
        @community.errors.add :community, "Only admin can delete the community"
      end

      render json: ErrorSerializer.new(@community).serializable_hash, status: :unprocessable_entity
    end

    def current_user_community_forums
      if current_user.community_forums.present?
        render json: CommunityForumSerializer.new(current_user.community_forums).serializable_hash, status: :ok
      else
        render json: { message: 'The forums are empty' }, status: :ok
      end
    end

    def sort_by_name
      if current_user.community_forums.present?
        sorted_forums = current_user.community_forums.order("name asc")
        render json: CommunityForumSerializer.new(sorted_forums).serializable_hash, status: :ok
      else
        render json: { message: 'Your forums are empty' }, status: :ok
      end
    end

    def sort_by_newest
      if current_user.community_forums.present?
        sorted_forums = current_user.community_forums.order(created_at: :desc)
        render json: CommunityForumSerializer.new(sorted_forums).serializable_hash, status: :ok
      else
        render json: { message: 'Forums are empty' }, status: :ok
      end
    end

    def sort_by_oldest
      if current_user.community_forums.present?
        sorted_forums = current_user.community_forums.order(created_at: :asc)
        render json: CommunityForumSerializer.new(sorted_forums).serializable_hash, status: :ok
      else
        render json: { message: 'There are no forums' }, status: :ok
      end
    end

    def view_forums_admin
      all_forums = BxBlockCommunityforum::CommunityForum.all
      render json: CommunityForumSerializer.new(all_forums).serializable_hash, status: :ok
    end

    def view_forums_non_admin
      all_forums = BxBlockCommunityforum::CommunityForum.select { |forum| !forum.admin?(current_user) }
      render json: CommunityForumSerializer.new(all_forums).serializable_hash, status: :ok
    end

    private

    def post_params
      params.require(:data)
            .require(:attributes)
            .permit(:message, :body, :mention, :account_id, :location, :community_forum_id, images: [], attachments: [])
    end

    def community_params
      params.require(:data).require(:attributes).permit(
        :name,
        :description,
        :topics,
        :profile_pic,
        :cover_pic,
        :post_request,
        :join_request,
        :labels_or_tags,
        :forum_category,
        :privacy
      )
    end

    def index_params
      params.permit(:page, :per_page)
    end

    def load_community
      @community = CommunityForum.find_by(id: params[:id])
    end
  end
end
