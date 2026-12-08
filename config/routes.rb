Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Root endpoint: browse all lost and found items
  root "items#index"

  # Authentication session endpoints
  get    "/login",  to: "sessions#new",     as: :login
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # Public and student item browsing and claim submission
  resources :items, only: [:index, :show] do
    resources :claims, only: [:create]
  end
end