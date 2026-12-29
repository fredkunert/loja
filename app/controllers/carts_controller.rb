class CartsController < ApplicationController
  before_action :require_customer, only: :checkout
  def show
    quantities = session[:cart] || {}
    products = Product.active.with_attached_image.where(id: quantities.keys).order(:id)

    if products.load.size != quantities.size
      session[:cart] = quantities.slice(*products.map { |product| product.id.to_s })
      flash.now[:alert] = "Produtos indisponíveis foram removidos do carrinho."
    end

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
    product = Product.active.find_by(id: params[:product_id])
    unless product
      redirect_to root_path, alert: "Produto indisponível.", status: :see_other
      return
    end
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

  def decrease
    cart = session[:cart] || {}
    key = params[:product_id]

    if cart.fetch(key, 0) > 1
      cart[key] -= 1
    else
      cart.delete(key)
    end

    session[:cart] = cart
    redirect_to cart_path, status: :see_other
  end

  class CheckoutError < StandardError; end

  def checkout
    cart = session[:cart] || {}

    if cart.empty?
      redirect_to cart_path, alert: "Seu carrinho está vazio.", status: :see_other
      return
    end

    Product.transaction do
      products = Product.active.where(id: cart.keys).order(:id).lock.to_a

      if products.size != cart.size
        raise CheckoutError, "Um produto do carrinho não está mais disponível."
      end

      order = current_customer.orders.create!

      products.each do |product|
        quantity = cart.fetch(product.id.to_s)

        if quantity > product.stock
          raise CheckoutError, "Estoque insuficiente para #{product.name}. Disponível: #{product.stock}."
        end

        order.order_items.create!(product: product, product_code: product.code,
                                  product_name: product.name, unit_price: product.price,
                                  quantity: quantity)
        product.update!(stock: product.stock - quantity)
      end
    end

    session.delete(:cart)
    redirect_to cart_path, notice: "Compra finalizada com sucesso!", status: :see_other
  rescue CheckoutError => error
    redirect_to cart_path, alert: error.message, status: :see_other
  end

  private

  def require_customer
    return if current_customer

    redirect_to login_path,
                alert: "Entre ou crie uma conta para finalizar a compra.",
                status: :see_other
  end

end