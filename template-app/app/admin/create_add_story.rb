ActiveAdmin.register BxBlockAddStory::CreateAddStory, as: 'add_story' do

  permit_params :account_id, :location, :image, tags: []

  index do
    selectable_column
    column :id
    column :account_id
    column :location
    column :tags do |obj|
      obj.tags.join(', ')
    end

    column 'Image' do |obj|
      if obj.image.attached?
        images_html = image_tag(url_for(obj.image), alt: "No image present", style: 'max-width: 100px; max-height: 100px;')
        images_html
      else
        'No images available'
      end
    end

    column 'Video' do |obj|
      if obj.image.attached?
        images_html = video_tag(url_for(obj.image),controls: true, style: 'max-width: 200px;')
        images_html
      else
        'No Videos available'
      end
    end
    column :created_at
  end

  form do |f|
    f.inputs "Add Story Details" do
      f.input :account_id
      f.input :location
      f.input :tags, as: :string, input_html: { multiple: true }
      f.input :image, as: :file
    end
    f.actions
  end

  show do
    attributes_table do
      row :id
      row :account_id
      row :location
      row :tags do |obj|
        obj.tags.join(', ')
      end

      row :Images do |obj|
        if obj.image.attached?
          images_html = image_tag(url_for(obj.image), alt: "No image available", style: 'max-width: 100px; max-height: 100px;')
          images_html
        else
          'No image is available'
        end
      end

      row :Videos do |obj|
        if obj.image.attached?
          images_html = video_tag(url_for(obj.image),controls: true, style: 'max-width: 200px;')
          images_html
        else
          'No video available'
        end
      end
      row :created_at
    end
  end

  filter :id
  filter :account_id
  filter :location
  filter :tags
  filter :created_at
  filter :updated_at
end
