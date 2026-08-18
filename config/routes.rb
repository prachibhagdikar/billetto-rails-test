Rails.application.routes.draw do
  get "events/index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  root "events#index"
  get "/auth", to: "auth#show"
  get "/sign-in", to: "auth#sign_in"
  resources :events, only: [:index] do
    member do
      post :vote
    end
    collection do
      post :import
    end
  end
  post "/sign-out", to: "sessions#destroy", as: :sign_out
  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
