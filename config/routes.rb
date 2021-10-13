Rails.application.routes.draw do
  root to: 'home#index'
  resources :games do
    collection do
      get :share_link
      get :filter_game
    end
  end
  resources :payments, only: :create

  resources :matches, only: [] do
    resources :predictions
  end
end
