ActiveAdmin.register BxBlockCommunityforum::CommunityForum, as: 'CommunityForum' do

  permit_params :name, :description, :topics, :profile_pic, :cover_pic, :post_request,:join_request, :labels_or_tags, :forum_category, :privacy, :body, :mention, :account_id, :location, :community_forum_id, images: [], attachments: [], tags: []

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
        column 'Images' do |group_post|
          group_post.images.map do |image|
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

    # f.inputs "Add New Post" do
    #   community_forum.posts&.each do |ppr|
    #     f.input :ppr.message, label: "Message"
    #     f.input :ppr.body, as: :text, label: "Body"
    #     f.input :ppr.account_id
    #     f.input :ppr.location
    #   end
    # end

    # f.inputs "Add New Post" do
    #   community_forum.posts.each do |post|
    #     f.inputs for: [:posts, post] do |ff|
    #       ff.input :message, label: "Message"
    #       ff.input :body, as: :text, label: "Body"
    #       ff.input :account_id
    #       ff.input :location
    #     end
    #   end
    # end

    f.actions
  end
end
