ActiveAdmin.register BxBlockContact::Contact, as: 'contact_us' do
  actions :index, :show, :destroy
  permit_params  :account_id, :full_name, :email, :contact_number, :subject, :details

  index do
    selectable_column
    id_column
    column :account_id
    column :full_name
    column :email
    column :contact_number
    column :subject
    column :details

    actions
  end
end