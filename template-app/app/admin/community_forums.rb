ActiveAdmin.register BxBlockCommunityforum::CommunityForum, as: 'CommunityForum' do

  permit_params :name, :description, :topics, :profile_pic, :cover_pic, :post_request,:join_request, :labels_or_tags, :forum_category, :privacy, :body, :mention, :account_id, :location, :community_forum_id, images: [], attachments: [], tags: [],  posts_attributes: [:id, :message, :body, :location, :account_id, tags: [], images: []]

  index do
    selectable_column
    column :id
    column :name
    column :account_id
    column :join_request
    column :status
    column :privacy
    column :created_at
    column :updated_at

    column 'Posts Body' do |community_forum|
      table_for community_forum.posts.each do |ppr|
        column :body
          ppr
        column :account_id
          ppr
        column :location
          ppr
        column :attachments
          ppr
        column :tags
          ppr
        column 'Images' do |post|
          post.images.map do |image|
              image_tag(url_for(image), style: 'max-width: 100px; max-height: 100px;')
          end
        end
          ppr
      end
    end
    actions
  end

  form do |f|
    f.inputs "Create Community Forum" do
      f.input :name
      f.input :account_id
      f.input :status
      f.input :join_request
      f.input :privacy
    end

    f.inputs "Add New Post" do
      f.has_many :posts, heading: false, allow_destroy: true do |post_form|
        post_form.input :body, as: :text, label: "Body"
        post_form.input :account_id
        post_form.input :location
        post_form.input :images, as: :file, input_html: { multiple: true }
        post_form.input :tags, as: :string, input_html: { multiple: true }
        post_form.input :community_forum_id, as: :hidden, input_html: { value: f.object.id }
      end
    end
    f.actions
  end

  show do
    attributes_table do
      row :id
      row :name
      row :account_id
      row :join_request
      row :status
      row :privacy
      row :created_at
      row :updated_at
    end

    panel "Posts" do
      table_for community_forum.posts do
        column :id
        column :body
        column :account_id
        column :location
        column :attachments
        column :tags
        column 'Images' do |post|
          post.images.map do |image|
            image_tag(url_for(image), style: 'max-width: 100px; max-height: 100px;')
          end.join('').html_safe
        end
      end
    end
  end

  controller do
    def destroy
      community_forum = BxBlockCommunityforum::CommunityForum.find(params[:id])
      community_forum.posts.destroy_all
      community_forum.destroy
      redirect_to admin_community_forums_path, notice: 'Community Forum was successfully deleted.'
    end
  end

  filter :id
  filter :name
  filter :account_id
  filter :join_request
  filter :privacy
  filter :status
  filter :created_at
  filter :updated_at
end
