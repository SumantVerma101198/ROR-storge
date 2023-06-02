Rails.application.routes.draw do
  get "/healthcheck", to: proc { [200, {}, ["Ok"]] }
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
  namespace :account_block, default: {format: :json} do
    # resource :accounts, only: %i(create) do
    resource :accounts do
      get :user_profile, on: :collection
    end
  end

  namespace :bx_block_login, default: {format: :json} do
    resource :logins, only: %i(create)
  end

  # ---------------Account------------------
  get '/accounts', to: "account_block/accounts#index"
  post '/accounts', to: "account_block/accounts#create"
  get '/search', to: "account_block/accounts#search"
  get '/logged_user', to: "account_block/accounts#logged_user"

  # -----------------Login------------------
  post '/logins', to: "bx_block_login/logins#create"


  namespace :bx_block_settings do
    resources :settings
    patch 'password', to: 'settings#password' 
  end

end
