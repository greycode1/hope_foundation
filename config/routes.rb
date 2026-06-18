Rails.application.routes.draw do
  devise_for :users

  root "pages#home"
  get "about", to: "pages#about"
  get "privacy", to: "pages#privacy"

  resources :campaigns, only: [ :index, :show ] do
    resources :donations, only: [ :new, :create ]
  end

  resources :donations, only: [ :show ] do
    member do
      get :success
    end
  end

  resources :my_donations, only: [ :index ]
  resource :billing_portal, only: [ :create ]

  namespace :admin do
    root "dashboard#show"
    resources :campaigns
    resources :donations, only: [ :index, :show ]
  end

  post "webhooks/stripe", to: "webhooks/stripe#create"

  get "up" => "rails/health#show", as: :rails_health_check
end
