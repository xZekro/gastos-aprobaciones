Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    resource :session, only: %i[create destroy]
    resource :me, only: :show, controller: "me"
    resources :cards, only: :index
    resources :card_transactions, only: :index do
      post :simulate, on: :collection
    end
    resources :expenses, only: %i[index show create] do
      member do
        post :submit
        post :approve
        post :reject
        post :request_info
      end
    end
    get "approvals/inbox", to: "approvals#inbox"
  end
end
