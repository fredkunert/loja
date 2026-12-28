class ApplicationController < ActionController::Base

  allow_browser versions: :modern


  stale_when_importmap_changes
  helper_method :current_customer

  private

  def current_customer
    @current_customer ||= Customer.find_by(id: session[:customer_id])
  end

  def log_in(customer)
    cart = session[:cart]
    reset_session
    session[:cart] = cart if cart.present?
    session[:customer_id] = customer.id
  end

end
