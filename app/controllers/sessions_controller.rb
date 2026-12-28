class SessionsController < ApplicationController
  def new
  end

  def create
    customer = Customer.find_by(email: params[:email])

    if customer&.authenticate(params[:password])
      log_in(customer)
      redirect_to cart_path, notice: "Login realizado!", status: :see_other
    else
      flash.now[:alert] = "E-mail ou senha incorretos."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Você saiu da conta.", status: :see_other
  end
end