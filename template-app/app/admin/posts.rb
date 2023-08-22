ActiveAdmin.register BxBlockPosts::Post, as: 'Post' do

  permit_params :body, :mention, :account_id, :location, :original_post_id, images: [], attachments: [], tags: []

  index do
    selectable_column
    column :id
    column :body
    column :account_id
    column :location
    column :original_post_id
    column :status
    column :tags do |obj|
      obj.tags.join(', ')
    end
    column 'Images' do |obj|
      if obj.images.attached?
        images_html = obj.images.map do |image|
          image_tag(url_for(image), alt: "No image available", style: 'max-width: 50px; max-height: 50px;')
        end.join.html_safe
        images_html
      else
        'No images available'
      end
    end

    column 'Videos' do |obj|
      if obj.images.attached?
        images_html = obj.images.map do |image|
        video_tag(url_for(image),alt: "No video available", controls: true, style: 'max-width: 200px;')
        end.join.html_safe
        images_html
      else
        'No videos available'
      end
    end

    column :created_at
  end

  form do |f|
    f.inputs "Post Details" do
      f.input :body, as: :text
      f.input :account_id
      f.input :location
      f.input :original_post_id
      f.input :tags, as: :string, input_html: { multiple: true }
      f.input :images, as: :file, input_html: { multiple: true }
    end
    f.actions
  end

  show do
    attributes_table do
      row :id
      row :body
      row :account_id
      row :location
      row :original_post_id
      row :status
      row :tags do |obj|
        obj.tags.join(', ')
      end
      row :images do |obj|
        if obj.images.attached?
          images_html = obj.images.map do |image|
            image_tag(url_for(image), alt: "No image available", style: 'max-width: 200px; max-height: 200px;')
          end.join.html_safe
          images_html
        else
          'No images available'
        end
      end
      row :videos do |obj|
        if obj.images.attached?
          images_html = obj.images.map do |image|
            video_tag(url_for(image), controls: true, style: 'max-width: 200px;')
        end.join.html_safe
          images_html
        else
          'No videos available'
        end
      end
      row :created_at
    end
  end
end
