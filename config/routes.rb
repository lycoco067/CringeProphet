Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Home
  root "home#index"

  # Predictions
  get "predict", to: "predictions#new", as: :new_prediction
  post "predict", to: "predictions#create", as: :predictions
  get "result/:id", to: "predictions#show", as: :prediction

  # Countries API (autocomplete)
  get "countries/search", to: "countries#search", as: :search_countries

  # Styleguide
  get "styleguide", to: "styleguide#index"
end
