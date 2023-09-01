ActiveAdmin.register BxBlockComments::Comment, as: 'comments' do

  actions :index, :show, :destroy
  
  permit_params :account_id, :commentable_id, :commentable_type, :comment, :parent_id

  show do
    attributes_table do
      row :id
      row :account_id
      row :commentable_type
      row :commentable_id
      row :comment
      row :created_at
      row :updated_at
    end
  end

  index do
    selectable_column
    id_column
    column :account_id
    column :comment
    column :commentable_id
    column :commentable_type
    column :created_at
    column :updated_at
    actions
  end

  form do |f|
    f.inputs 'comments' do
      f.input :account_id
      f.input :comment
      f.input :commentable_id
      f.input :commentable_type, input_html: { value: 'BxBlockPosts::Post' }
    end
    f.actions
  end

  filter :comment
  filter :commentable_type
  filter :created_at
  filter :updated_at
  filter :commentable_id
  
end
