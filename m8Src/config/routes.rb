Rails.application.routes.draw do


  #====================================================================================================================
  #! Home
  #====================================================================================================================

  get  'home' => 'home#index', as: :home
  get  'home/index'


  #====================================================================================================================
  #! Account: login, signup, password reset (all under /acct/)
  #====================================================================================================================

  scope 'acct', as: 'acct' do

    # AccountAccessController
    get  'login'  => 'account_access#login',        as: :login
    post 'login'  => 'account_access#authenticate'
    post 'logout' => 'account_access#logout',       as: :logout

    # AccountSignupController
    get  'signup'          => 'account_signup#start',    as: :signup
    post 'signup'          => 'account_signup#submit'
    get  'signup/confirm'  => 'account_signup#verify',   as: :signup_confirm
    post 'signup/confirm'  => 'account_signup#confirm'
    get  'signup/complete' => 'account_signup#complete', as: :signup_complete

    # AccountPasswordController
    get  'password'          => 'account_password#forgot',   as: :password
    post 'password'          => 'account_password#submit'
    get  'password/reset'    => 'account_password#choose',   as: :password_reset
    post 'password/reset'    => 'account_password#save'
    get  'password/complete' => 'account_password#complete', as: :password_complete
  end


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
