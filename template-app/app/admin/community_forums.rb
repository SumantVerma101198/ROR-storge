ActiveAdmin.register BxBlockCommunityforum::CommunityForum, as: 'CommunityForum' do

  permit_params :name, :description, :topics, :profile_pic, :cover_pic, :post_request,:join_request, :labels_or_tags, :forum_category, :privacy, :body, :mention, :account_id, :location, :community_forum_id, images: [], attachments: [], tags: [],  posts_attributes: [:id, :message, :body, :location, :account_id, tags: [], images: []]

  index do
    selectable_column
    column :id
    column :name
    column :description
    column :account_id
    column :post_request
    column :join_request
    column :status
    column :labels_or_tags
    column :created_at

    column 'Posts Data' do |community_forum|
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
      f.input :description
      f.input :post_request
      f.input :status
      f.input :join_request
      f.input :labels_or_tags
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
end
