class ProductsController < ApplicationController
  before_action :require_admin, except: :index
  before_action :set_product, only: [:edit, :update, :confirm_destroy, :destroy]

  def index
    @products = Product.active.with_attached_image.order(:id)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to root_path, notice: "Produto cadastrado!", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to root_path, notice: "Produto atualizado!", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def confirm_destroy
  end

  def destroy
    @product.update!(archived_at: Time.current)
    redirect_to root_path, notice: "Produto excluído da vitrine.", status: :see_other
  end

  private

  def set_product
    @product = Product.active.find_by(id: params[:id])
    return if @product

    redirect_to root_path, alert: "Produto indisponível.", status: :see_other
  end

  def require_admin
    return if current_customer&.admin?

    redirect_to root_path, alert: "Apenas administradores podem gerenciar produtos.", status: :see_other
  end

  def product_params
    params.require(:product).permit(:name, :code, :description, :price, :stock, :image)
  end
end