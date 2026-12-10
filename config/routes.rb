Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "items#index"
  resources :places, only: :index
  resource :registration, only: %i[new create] do
    get :verify
    post :confirm
  end
  resource :session, only: %i[new create destroy]
  resources :notifications, only: %i[index]
  resources :items, only: %i[index show new create] do
    member do
      get :manage
      patch :collect
      patch :end_window
    end
    resources :claims, only: %i[create] do
      member do
        patch :approve
      end
    end
  end
end
