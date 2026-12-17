Rails.application.routes.draw do


  #====================================================================================================================
  #! Home
  #====================================================================================================================

  get  'home' => 'home#index', as: :home
  get  'home/index'


  #====================================================================================================================
  #! Allowed
  #====================================================================================================================

  post 'allowed/authenticate', as: :authenticate
  post 'allowed/deauthenticate', as: :logout

  get 'allowed/reset_request', as: :reset_request
  post 'allowed/reset_activate', as: :reset_activate
  get 'allowed/reset_confirmation'
  post 'allowed/reset_confirmation', as: :reset_confirmation
  get 'allowed/reset_complete', as: :reset_complete


  #====================================================================================================================
  #! Signup
  #====================================================================================================================

  get  'signup/start_account', to: 'signup#start_account', as: :signup_start_account
  post 'signup/start_account', to: 'signup#start_account'

  get 'signup/account_notification', to: 'signup#account_notification', as: :account_notification
  get 'signup/account_confirmation', to: 'signup#account_confirmation', as: :account_confirmation
  get 'signup/signup_complete', to: 'signup#signup_complete', as: :signup_complete


  #====================================================================================================================
  #! Login / Auth
  #====================================================================================================================

  get "login/index", as: :login


  #====================================================================================================================
  #! Admin Users
  #====================================================================================================================

  # /admin_users(/:sas_main_view) and /admin_users/rcrd/:sas_keyval(/:sas_view(/:sas_child))
  sas_routes :admin_users


  #====================================================================================================================
  #! Admin ValueLists
  #====================================================================================================================

  # /admin_valuelists(/:sas_main_view) and /admin_valuelists/rcrd/:sas_keyval(/:sas_view(/:sas_child))
  sas_routes :admin_valuelists


  #====================================================================================================================
  #! About
  #====================================================================================================================

  get  'about', to: 'about#index', as: :about
  get  'about/index'

  get  'about/terms'
  get  'terms', to: 'about#terms', as: :terms


  #====================================================================================================================
  #! Wigets Demos
  #====================================================================================================================

  get "widgets/menus"
  get "widgets/buttons"
  get "widgets/forms"


  #====================================================================================================================
  #! Rails Notes
  #====================================================================================================================

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")

  root "home#index"
end
