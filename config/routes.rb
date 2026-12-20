Rails.application.routes.draw do

  get 'stats/counts' => 'stats#counts'
  get 'stats/statistiken' => 'stats#statistics'

  post 'subscriptions/create'
  delete 'subscriptions/destroy'
  get 'subscription/confirm/:confirmation_token' => 'subscriptions#confirm', as: 'subscriptions_confirm'
  get 'subscription/unsubscribe/:item_type/:unsubscribe_token' => 'subscriptions#destroy', as: 'subscriptions_unsubscribe'
  delete 'subscription/unsubscribe' => 'subscriptions#unsubscribe_user', as: 'subscriptions_unsubscribe_user'

  get 'reactivate/:token' => 'item_reactivation#reactivate', as: 'reactivate'

  get 'welcome/index'
  ActiveAdmin.routes(self)

  devise_for :users, :controllers => {confirmations: 'confirmations'}

  resources :offers do
    get :created, on: :collection
    resources :answers, only: :create

    member do
      put :toggle_active
      match :owner_show, via: [:get, :post]
      post :request_owner_link
    end
  end

  resources :requests do
    get :created, on: :collection
    resources :answers, only: :create

    member do
      put :toggle_active
      match :owner_show, via: [:get, :post]
      post :request_owner_link
    end
  end

  # Accept forms opened before replies moved under the listing URL.
  resources :answers, only: :create

  root to: 'welcome#index'
end
