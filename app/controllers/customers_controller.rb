class CustomersController < ApplicationController
  def new
    @customer = Customer.new
  end

  def create
    @customer = Customer.new(customer_params)

    if @customer.save
      log_in(@customer)
      redirect_to cart_path, notice: "Cadastro realizado!", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def customer_params
    params.require(:customer).permit(
      :name, :cpf, :email, :password, :password_confirmation
    )
  end
end