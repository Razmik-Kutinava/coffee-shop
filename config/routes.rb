Rails.application.routes.draw do
  mount_avo
  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"

  namespace :api do
    get "categories", to: "categories#index"
    get "products", to: "products#index"
    get "products/:id", to: "products#show"
    post "cart/add", to: "cart#add"
    get "cart", to: "cart#show"
    delete "cart/items/:index", to: "cart#destroy"
    patch "cart/items/:index", to: "cart#update"
    post "orders", to: "orders#create"
    get "orders/:id", to: "orders#show"
    post "promo_codes/apply", to: "promo_codes#apply"
  end
end
