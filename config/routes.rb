Rails.application.routes.draw do
  
  devise_for :users, controllers: {
    sessions: 'users/sessions'
  }

  root to: 'home#index'
  resources :games do
    collection do
      get :share_link
      get :filter_game
      post :pay_now
      get :check_email
    end
    get :invite_user, on: :member
  end
  resources :payments, only: :create

  resources :matches, only: [] do
    resources :predictions do
      collection do 
     get :bank_details
     get :full_game_detail
   end
    end
  end

  namespace :dashboard do
    resources :home, only: :index
    resources :games, only: :index do
      get :get_matches
    end
    resources :players
    resources :scores
    resources :manage_advertise
  end

end
