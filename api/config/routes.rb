Rails.application.routes.draw do
devise_for :users, controllers: {
  sessions: "users/sessions",
  registrations: "users/registrations"
}
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  get "me", to: "current_user#show"
  get "csrf_token", to: "csrf_tokens#show"
  get "categories", to: "categories#index"
  resources :bank_accounts, only: [ :index, :create ] do
    resources :bank_statements, only: [ :index, :create, :show, :destroy ]
      resources :transactions, only: [ :index, :update ]
  end
end
