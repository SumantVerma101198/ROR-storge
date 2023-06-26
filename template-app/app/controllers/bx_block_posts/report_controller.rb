module BxBlockPosts
	class ReportController < ApplicationController
    before_action :get_post, only: [:create , :destroy ]
	 # def index
  #     @reports = current_user&.reports
  #     if  @reports.present?
  #       render json: BxBlockPosts::ReportSerializer.new(@reports, params: {current_user_id: current_user.id}).serializable_hash , status: :ok
  #     else
  #       render json: {message: "No Data Available"}, status: :ok
  #     end
  #   end
 
    def create
      if  @post.present?
        @report = current_user&.reports.find_by(post_id: @post&.id)
        if !@report.present?
          @report = BxBlockPosts::Report.new(report_params)
          @report.account_id=current_user.id
          @report.save
          render json: { message: "Post reported!" , data: @post}, status: :ok
        else
          render json: { message: "Post already reported!" }, status: :ok
        end
      else
         render json: {message: "No Post Available", data: ["No Post Available"]}, status: :ok
      end 
    end


    def destroy
      @report = current_user&.reports.find_by(post_id: params[:id])
      if @report.present?
        @report.destroy
        render json: { message: "Report removed." } , status: :ok
      else
        render json: { message: "No Data Available." } , status: :ok
      end
    end

    def report_post
    page_no = params[:page].present? && params[:page].to_i > 0 ? params[:page] : 1
      per_page = params[:per_page].present? && params[:per_page].to_i > 0 ? params[:per_page] : 5
   posts = BxBlockPosts::Post.page(page_no).per(per_page).joins(:reports).where.not(bx_block_posts_reports: { id: nil }).where(bx_block_posts_reports: {account_id: current_user.id})
     report_posts = posts
    if posts.any?
        render json: PostSerializer.new(report_posts, params: {current_user: current_user}, meta: { pagination: { prev_page: posts.prev_page, current_page: posts.current_page, next_page: posts.next_page, total_pages: posts.total_pages, total_count: posts.count }}).serializable_hash
      else
        render json: { posts: [] }, status: :ok
      end

  end

    private
    def get_post
      @post =  BxBlockPosts::Post.find_by(id: params[:post_id])
    end

    def report_params
    	params.permit(:post_id, :account_id, :reason)
    end 
end
end
