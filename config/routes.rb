Rails.application.routes.draw do
  devise_for :users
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
     get :bank_details, on: :collection
    end
  end
end
