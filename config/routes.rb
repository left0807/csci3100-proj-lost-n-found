Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
  resource :session, only: %i[new create destroy]
  resources :items, only: %i[show new create]
end
