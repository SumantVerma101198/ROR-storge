ActiveAdmin.register AccountBlock::Account, as: 'Accounts' do

  permit_params :first_name, :last_name, :full_phone_number, :country_code, :phone_number, :email, :activated, :device_id, :unique_auth_id, :password_digest, :type, :user_name, :platform, :user_type, :app_language_id, :last_visit_at, :is_blacklisted, :suspend_until, :status, :full_name, :role_id, :gender, :date_of_birth, :age, :terms_and_condition, :place, :bio, :is_private
  
  index do
    selectable_column
    id_column
    column :first_name
    column :last_name
    column :email 
    column :user_name
    column :created_at
    column :updated_at
    actions
  end
  
end
