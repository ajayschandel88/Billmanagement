# config/routes.rb
Rails.application.routes.draw do
  devise_for :users
  # devise_for :users, controllers: {
  #   sessions:      "users/sessions",
  #   registrations: "users/registrations"
  # }

  root "dashboard#index"

  get  "dashboard",        to: "dashboard#index",   as: :dashboard

  resources :products do
    member do
      patch :toggle_active
      get   :price_info
    end
  end

  resources :invoices do
    member do
      patch :mark_paid
      get   :print
      get   :download_pdf
    end
    collection do
      get :export_csv
    end
  end

  resources :stocks,   only: [:index, :new, :create], controller: "stocks"
  resources :wastages, only: [:index, :new, :create]
end
