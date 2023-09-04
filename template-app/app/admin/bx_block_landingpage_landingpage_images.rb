ActiveAdmin.register BxBlockLandingpage::LandingpageImage, as: "landingpage_image" do
  # See permitted parameters documentation:
  # https://github.com/activeadmin/activeadmin/blob/master/docs/2-resource-customization.md#setting-up-strong-parameters
  #
  # Uncomment all parameters which should be permitted for assignment
  #
  permit_params :image
  #
  # or
  #
  # permit_params do
  #   permitted = []
  #   permitted << :other if params[:action] == 'create' && current_user.admin?
  #   permitted
  # end

  show do
    attributes_table do
      row :id
      row :created_at
      row :updated_at
      row 'Image' do |image|
        if image.image.attached?
          image_tag(url_for(image.image), style: 'max-width: 100px; max-height: 70px;')
        else
          'No image available'
        end
      end 
    end
  end


  index do
    selectable_column
    id_column
    column 'image' do |obj|
      if obj.image.attached?
        image_tag(url_for(obj.image), style: 'max-width: 50px; max-height: 50px;')
      else
        'No image available'
      end
    end
    column :created_at
    column :updated_at
    actions
  end

  form do |f|
    f.input :image, as: :file

    f.actions
  end
  filter :id_in, label: 'Image ID', as: :select, collection: proc { BxBlockLandingpage::LandingpageImage.pluck(:id) }  
  filter :created_at
  filter :updated_at
end
