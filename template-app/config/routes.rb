Rails.application.routes.draw do
  get '/healthcheck', to: proc { [200, {}, ['Ok']] }
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
  namespace :account_block, default: { format: :json } do
    # resource :accounts, only: %i(create) do
    resource :accounts do
      get :user_profile, on: :collection
    end
  end

  namespace :bx_block_login, default: { format: :json } do
    resource :logins, only: %i[create]
  end

  namespace :bx_block_landingpage do
    resources :landingpage_images
  end

  namespace :bx_block_friendlist do
    resources :friendships do 
      member do
        get 'friend_profile'
      end
    end

    post "mutual_friends", to: "friendships#mutual_friends"
  end

  namespace :bx_block_friendlist do
    resources :friend_requests 
    resources :block_users
  end


  namespace :bx_block_landingpage do
    resources :landingpage_contents
  end
  # -----------------Groups------------------
  namespace :bx_block_groups do
    get 'invitations', to: 'groups#invitations'
    get 'search_accounts', to: 'groups#search_accounts'
    get 'general', to: 'groups#general'
    post 'accept_invitation/:invitation_id', to: 'groups#accept_invitation', as: 'accept_invitation'
    resources :groups do
      member do
        post 'add_member/:account_id', action: 'add_member', as: 'add_member'
        delete 'remove_member/:account_id', action: 'remove_member', as: 'remove_member'
        delete 'leave_group', action: 'leave_group', as: 'leave_group'
        post 'send_invite', action: 'send_invite',as: 'send_invite'
        get 'group_info', to: 'groups#group_info'
        post 'create_post', action: 'create_post', as: 'create_post'
        put 'mute'
        put 'unmute' 
      end
    end
  end

  # -----------------content management------------------
  namespace :bx_block_content_management do
    resources :folders do
      member do
        patch 'hide'
        patch 'unhide'
      end
    end
    resources :image 
      get 'image_search', to: 'image#search'
      patch 'move_image', to: 'image#move'
    resources :audio 
      get 'audio_search', to: 'audio#search'
      patch 'move_audio', to: 'audio#move'
    resources :documents do
      collection do
        get :sort_newest
        get :sort_oldest
        get :sort_az
        get :list_of_folder_and_document
        get :search
        get :sort_by_folder
        get :recent_tag_searches  
      end
      member do
        put :move
        put :hide
        put :unhide
        post :share_document
      end
    end
    get 'list_of_folder_and_video', to: 'videos#list_of_folder_and_video'
    resources :videos do 
      collection do
        get :search
        get :recent_tag_searches 
      end
      member do 
        put :move
        post :share_video
      end
    end
  end

  namespace :bx_block_forgot_password do
    resources :otps, only: [:create]
    resources :otp_confirmations, only: [:create]
    resources :passwords, only: [:create] do
      get :password_link, on: :collection
    end
    # get '/password_reset', to: 'passwords#password_reset'
    # put '/new_password_set', to: 'passwords#new_password_set'
  end
  get '/otp_confirmation', to: 'bx_block_profile/passwords#otp_confirmation'
  put '/new_password_set', to: 'bx_block_profile/passwords#new_password_set'
  post '/bx_block_forgot_password/otps', to: 'bx_block_forgot_password/otps#create'
  # get '/password_reset', to: 'bx_block_profile/passwords#password_reset'
  # ---------------Account------------------
  get '/accounts', to: 'account_block/accounts#index'
  post '/accounts', to: 'account_block/accounts#create'
  get '/search', to: 'account_block/accounts#search'
  get '/logged_user/:id', to: 'account_block/accounts#logged_user'
  get '/specific_account/:id', to: 'account_block/accounts#specific_account'
  put '/change_phone_number/:id', to: 'account_block/accounts#change_phone_number'
  put '/change_email_address/:id', to: 'account_block/accounts#change_email_address'


  # -----------------Login------------------
  post '/logins', to: 'bx_block_login/logins#create'

  # --------------------Terms and conditions---------
  get '/terms_and_conditions', to: 'bx_block_terms_and_conditions/terms_and_conditions#index'

  namespace :bx_block_settings do
    resources :settings
    resources :event
    resources :invitation
    get 'pending_events', to: 'invitation#pending_events'
    get 'my_events',to: 'invitation#my_events'
    get 'recomended', to: 'event#recomended_events'
    patch 'accept_invite', to: 'invitation#accept_invite'
    patch 'reject_invite', to: 'invitation#reject_invite'
    post 'invite', to: 'invitation#invite'
    post 'attending', to: 'invitation#attending'
    patch 'password', to: 'settings#password'
    patch 'deactivate', to: 'settings#deactivate'
    patch 'profile_update', to: "settings#update_profile"
    get 'show_profile', to: "settings#show_profile"
    get 'search_accounts', to: 'event#search_accounts'
  end

  # --------------------Contact US---------------
  namespace :bx_block_contact do
    resources :contact, only: %i[index create show destroy update]
  end

  # ----------------Activity feed (add story)---------
  namespace :bx_block_add_story do
    resources :add_stories, only: [:index, :create, :show, :destroy, :update]
    resources :create_add_stories, only: [:index, :create, :show, :destroy, :update]
  end

  namespace :bx_block_add_story do
    resources :set_locations, only: [:index, :create]
  end

  # ----------------Chat Inbox and Group chat-------------
  namespace :bx_block_chat do
    resources :chats
    get '/search', to: 'chats#search'
    get '/search_messages', to: 'chats#search_messages'
    get '/history', to: 'chats#history'
    post '/create_message_one_to_one', to: 'messages#create_message_one_to_one'
    post '/show_all_messages_one_to_one', to: 'messages#show_all_messages_one_to_one'
    delete '/delete_message_one_to_one', to: 'messages#delete_message_one_to_one'
    put '/read_message_one_to_one', to: 'messages#read_message_one_to_one'
    put '/mute_message_one_to_one', to: 'messages#mute_message_one_to_one'
    delete '/leave_chat', to: 'messages#leave_chat'
    get '/friends_for_chatting', to: 'messages#friends_for_chatting'
    post '/show_media', to: 'messages#show_media'
    get '/online_friends', to: 'messages#online_friends'
    put '/current_user_offline', to: 'messages#current_user_offline'
    put '/current_user_online', to: 'messages#current_user_online'
    get '/show_all_unread_messages', to: 'messages#show_all_unread_messages'
    resources :messages
  end
  get '/all_unread_messages', to: 'bx_block_chat/messages#all_unread_messages'
  put '/read_particular_message/:id', to: 'bx_block_chat/messages#read_particular_message'
  put '/mute_notification/:id', to: 'bx_block_chat/messages#mute_notification'

  patch '/read_messages', to: 'bx_block_chat/chats#read_messages'

  post '/add', to: 'bx_block_chat/chats/add_user#add'
  get '/add_user', to: 'bx_block_chat/chats/add_user#index'

  namespace :bx_block_push_notifications do
    resources :push_notifications
  end
  
  namespace :bx_block_notifications do
    resources :notifications
  end

  namespace :bx_block_notifications do
    resources :notifications
  end

  # ------------------Post creations----------
  namespace :bx_block_posts do
    resources :posts
    resources :report
    get 'report_post', to: 'report#report_post'
    post '/chat_and_quick_message', to: 'posts#chat_and_quick_message'
    post '/create_report_notification', to: 'posts#create_report_notification'
    post '/reported_post_delete_notification', to: 'posts#reported_post_delete_notification'
    get '/tagged_from_body', to: 'posts#tagged_from_body'
    get '/tagged', to: 'posts#tagged'
  end

  namespace :bx_block_comments do
    resource :comments
     get '/display_comments', to:'comments#display_comments'
    # get '/likes', to:'comments#like_count'
    # get '/comment_count', to: 'comments#comment_count'
     post 'reply', to: 'comments#reply'
     get 'replies', to: 'comments#replies'
     get 'reply_count', to: 'comments#reply_count'
  end
  # ----------------Activity feed (add story)---------
  namespace :bx_block_add_story do
    resources :add_stories, only: [:index, :create, :show, :destroy, :update]
  end

  namespace :bx_block_like do
    resources :likes
  end


  namespace :bx_block_invitation do
    get 'pending_events', to: 'invitation#pending_events'
    get 'my_events',to: 'invitation#my_events'
  end

  # ----------------Community Forum-----------------
  namespace :bx_block_communityforum do
    resources :community_forums
    resources :community_joins
    get '/current_user_community_forums', to: 'community_forums#current_user_community_forums'
    get '/sort_by_name', to: 'community_forums#sort_by_name'
    get '/sort_by_newest', to: 'community_forums#sort_by_newest'
    get '/sort_by_oldest', to: 'community_forums#sort_by_oldest'
    put '/accept', to: 'community_joins#accept'
    put '/reject', to: 'community_joins#reject'
    post '/invite', to: 'community_joins#invite'
    get '/view_forums_admin', to: 'community_forums#view_forums_admin'
    get '/view_forums_non_admin', to: 'community_forums#view_forums_non_admin'
    post '/non_admin_post_creation', to: 'community_forums#non_admin_post_creation'
    post '/admin_post_creation', to: 'community_forums#admin_post_creation'
  end

  namespace :bx_block_contentflag do 
    resources :contentflag
    post '/delete', to: 'contentflag#delete'
  end

end
