Rails.application.routes.draw do
	root to: 'home#index'
  resources :games do
    get :filter_game, on: :collection
  end

  resources :matches, only: [] do 
  	resources :predictions
  end
end
