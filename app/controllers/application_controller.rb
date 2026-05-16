class ApplicationController < ActionController::Base
  # before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
   
  helper_method :owner?

  protected

  def configure_permitted_parameters
    @user = User.first
    current_user = User.first
    devise_parameter_sanitizer.permit(:sign_up,   keys: [:full_name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:full_name])
  end

  def owner?
    @user = User.first
    current_user = User.first
    current_user&.owner?
  end

  def require_owner!
    unless owner?
      redirect_to root_path, alert: "Access denied. Owner privileges required."
    end
  end
end