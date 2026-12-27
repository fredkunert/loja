class CartsController < ApplicationController
  def show
    quantities = session[:cart] || {}
    products = Product.where(id: quantities.keys).order(:id)

    @items = products.map do |product|
      quantity = quantities.fetch(product.id.to_s)

      {
        product: product,
        quantity: quantity,
        subtotal: product.price * quantity
      }
    end

    @total = @items.sum { |item| item[:subtotal] }
  end

  def add
    product = Product.find(params[:product_id])
    cart = session[:cart] || {}
    key = product.id.to_s
    quantity = cart.fetch(key, 0)

    if quantity >= product.stock
      redirect_to cart_path, alert: "Não há estoque para adicionar mais uma unidade."
      return
    end

    cart[key] = quantity + 1
    session[:cart] = cart

    redirect_to cart_path, notice: "#{product.name} foi adicionado ao carrinho."
  end
end