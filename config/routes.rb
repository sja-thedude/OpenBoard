Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  authenticated :user do
    root to: "dashboard#show", as: :authenticated_root
  end
  root to: redirect("/users/sign_in")

  get "dashboard", to: "dashboard#show", as: :dashboard
  get "search", to: "search#index", as: :search

  resources :projects do
    member do
      patch :archive
      patch :unarchive
    end
    resource :settings, only: [ :show, :update ], controller: "project_settings", as: :settings
  end

  resources :boards, only: [ :show ] do
    resources :columns, only: [ :create ]
  end

  resources :columns, only: [ :update, :destroy ] do
    collection { patch :reorder }
    resources :tasks, only: [ :create ]
  end

  resources :tasks, only: [ :show, :update, :destroy ] do
    member { patch :move }
    resources :comments, only: [ :create ]
    resources :attachments, only: [ :create ]
    resources :time_entries, only: [ :create ]
    resources :task_labels, only: [ :create ]
  end

  resources :comments, only: [ :destroy ]
  resources :attachments, only: [ :destroy ]
  resources :time_entries, only: [ :destroy ]
  resources :task_labels, only: [ :destroy ]

  resources :labels, except: [ :show ]

  resources :notifications, only: [ :index ] do
    member { patch :read }
    collection { patch :read_all }
  end

  resource :organization, only: [ :show, :edit, :update ], controller: "organizations"
  resources :members, only: [ :index, :new, :create, :update, :destroy ]

  namespace :api do
    namespace :v1 do
      resources :projects, only: [ :index, :show ]
      resources :boards, only: [ :show ]
      resources :tasks, only: [ :index, :show, :update ]
      resources :notifications, only: [ :index ]
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
