Rails.application.routes.draw do

  devise_for :users, path: '',
             path_names: {
               sign_in: "login",
               sign_up: "/advertiser/sign_up",
               edit: 'user/edit',
             },
             controllers: {
               sessions: 'users/sessions',
               registrations: 'users/registrations',
               passwords: 'users/passwords'
             }

  devise_for :organizers,
             path: 'organizers',
             class_name: 'User',
             controllers: {
               registrations: 'organizers/registrations',
             },
             only: [:registrations]

  root to: 'home#index'
  resources :home, only: :index do
    collection do
      get :privacy_policy
      get :contact_us
      get :accept_cookies
      get :how_to
      post :send_mail
    end
  end
  resources :games, except: [:index, :destroy] do
    collection do
      get :share_link
      get :filter_game
      post :pay_now
      post :pay_now_eft
      get :check_email
      post :reset_session
      post :advertise_plans
      post :advertise_paypal_create_order
      post :advertise_paypal_capture_order
      post :upload_players
      get :qr_code_pdf_download
      get :custom_new
    end
    member do
      # get :check_advertise
      get :approve_banner
      get :invite_user
      post :sponsor_yoco
      post :sponsor_paypal_create_order
      post :sponsor_paypal_capture_order
    end
  end
  resources :payments, only: :create

  resources :matches, only: [] do
    resources :predictions do
      collection do
        get :bank_details
        get :full_game_detail
        get :player_image
        get :scores
      end
    end
  end

  resources :predictions, only: [] do
    collection do
      post :complete_paypal_checkout
      get :click_count
      get :update_prediction
      post :prediction_info
    end
  end

  namespace :dashboard do
    resources :home, only: :index
    resources :games, only: %i[index show] do
      get :get_matches
    end
    get 'export_csv', to: 'games#export_csv'
    resources :players
    resources :scores
    resources :manage_advertise, only: [:index, :new, :create] do
      collection do
        post :change_payment_status
        get :my_advertises
      end
    end
    resources :share_games, only: :index
    resources :manage_banners
    resources :how_to
    resources :preload_games do
      collection do
        post :toggle_status
        get :score
        post :save_score
        post :upload_players
      end
    end
    resource :profiles, only: [:edit, :update]
  end

end
