Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "items#index"

  # Authentication session endpoints
  get    "/login",  to: "sessions#new",     as: :login
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # Student claims tracking dashboard
  get "/my_claims", to: "claims#my_claims", as: :my_claims

  # Item browsing and nested claim submission
  resources :items, only: [ :index, :show, :new, :create ] do
    member do
      patch :mark_collected
    end
    resources :claims, only: [ :create ]
  end

  # Staff claim lifecycle actions
  resources :claims, only: [] do
    member do
      patch :approve
      patch :reject
    end
  end
end
