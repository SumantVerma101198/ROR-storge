module BxBlockContentflag
	class ContentflagController < ApplicationController
		before_action :current_user

		def index
		  page_no = params[:page].present? && params[:page].to_i > 0 ? params[:page] : 1
		  per_page = params[:per_page].present? && params[:per_page].to_i > 0 ? params[:per_page] : 5
		  posts = BxBlockPosts::Post.page(page_no).per(per_page).joins(:reports).where.not(bx_block_posts_reports: { id: nil })
		  report_posts = posts
		  if posts.any?
		  	render json: ContentflagSerializer.new(report_posts, params: {current_user: current_user}, meta: { pagination: { prev_page: posts.prev_page, current_page: posts.current_page, next_page: posts.next_page, total_pages: posts.total_pages, total_count: posts.count, report_count: posts.count }}).serializable_hash
		  else
		  	render json: { posts: [] }, status: :ok
		  end
		end

		def delete
		 choice = params[:choice]
		 if choice == "post"
		 	post = BxBlockPosts::Post.find_by(id: params[:id])
		 	post.destroy
		 	render json: {message: "post deleted successfully!"}
		 else
		 	user = AccountBlock::Account.find_by(id: params[:id])
		 	destroy_associated
		 	user.delete
		 	render json: {message: "user deleted successfully!"}
		end
	end

		private

		def destroy_associated
      comment = BxBlockComments::Comment.where(account_id: params[:id])
      push_notifications = BxBlockPushNotifications::PushNotification.where(account_id: params[:id])
      group = BxBlockGroups::Invitation.where(account_id: params[:id])
      contact = BxBlockContact::Contact.where(account_id: params[:id])
      notifications = BxBlockNotifications::Notification.where(account_id: params[:id])
      posts = BxBlockPosts::Post.where(account_id: params[:id])
      reports = BxBlockPosts::Report.where(account_id: params[:id])
      stories = BxBlockAddStory::AddStory.where(account_id: params[:id])

      comment.destroy_all if comment.present?
      push_notifications.destroy_all if push_notifications.present?
      group.destroy_all if group.present?
      contact.destroy_all if contact.present?
      notifications.destroy_all if notifications.present?
      posts.destroy_all if posts.present?
      reports.destroy_all if reports.present?
      stories.destroy_all if stories.present?
    end
	end
end
