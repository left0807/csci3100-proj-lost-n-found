Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "items#index"
  resource :session, only: %i[new create destroy]
  resources :items, only: %i[index show new create] do
    resources :claims, only: %i[create]
  end
end
