Rails.application.routes.draw do

  root "products#index"
  get "up" => "rails/health#show", as: :rails_health_check
  get "/carrinho", to: "carts#show", as: :cart
  post "/carrinho/itens", to: "carts#add", as: :cart_items
  delete "/carrinho/itens/:product_id", to: "carts#decrease", as: :decrease_cart_item
  post "/carrinho/finalizar", to: "carts#checkout", as: :checkout
  get  "/cadastro", to: "customers#new",    as: :signup
  post "/cadastro", to: "customers#create"

  get    "/login",  to: "sessions#new",     as: :login
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout
  resources :products, only: [:new, :create, :edit, :update, :destroy] do
    get :confirm_destroy, on: :member
  end

end
