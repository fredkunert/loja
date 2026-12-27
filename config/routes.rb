Rails.application.routes.draw do

  root "products#index"
  get "up" => "rails/health#show", as: :rails_health_check
  get "/carrinho", to: "carts#show", as: :cart
  post "/carrinho/itens", to: "carts#add", as: :cart_items

end
