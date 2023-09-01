ActiveAdmin.register BxBlockSettings::Event,  as: 'events' do 

   actions :index, :show, :destroy

   permit_params :name, :start_date, :start_time, :privacy, :category, :location, :link, :details, :deleted, :account_id

   show do
    attributes_table do
      row :id
      row :name
      row :start_date
      row :start_time
      row :privacy
      row :category
      row :location
      row :link
      row :account_id
      row :details
      row :created_at
      row :updated_at
    end
  end

  index do
    selectable_column
    id_column
    column :name
    column :privacy
    column :link
    column :category
    column :start_time
    column :start_date
    column :details
    column :account_id
    column :created_at
    column :updated_at
    column :account_id
    actions
  end

  form do |f|
    f.inputs 'Events' do
      f.input :name
      f.input :privacy
      f.input :location
      f.input :category
      f.input :link
      f.input :start_time
      f.input :start_date
      f.input :account_id
    end
    f.actions
  end

  filter :name
  filter :invitations, as: :select,
  collection: proc { BxBlockSettings::Invitation.all.order('id ASC').map { |i| [[i.account.user_name].join(' '), i.id] } }
  filter :category
  filter :start_date
  filter :start_time
  filter :privacy
  filter :labels
  filter :created_at
  filter :updated_at
end
