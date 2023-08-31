ActiveAdmin.register BxBlockTermsAndConditions::TermsAndCondition, as: 'Terms And Conditions' do

  permit_params :account_id, :description

  index do
    selectable_column
    id_column
    column :account_id
    column :description
    actions
  end

  show do
    attributes_table do
      row :account_id
      row :description
    end
  end

  form do |f|
    f.inputs 'Terms and Conditions' do
      f.input :account_id
      f.input :description
    end

    f.actions
  end
  filter :account_id
  filter :description
end