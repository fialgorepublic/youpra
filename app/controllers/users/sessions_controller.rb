# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  layout 'dashboard'
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    return redirect_back fallback_location: new_user_session_path, alert: 'Invalid credentials.' if user_params[:email].blank? || user_params[:password].blank?
    self.resource = User.where(email: user_params[:email], role: [1, 2, 3, 4]).first

    if self.resource.present? && self.resource.valid_password?(user_params[:password])
      set_flash_message!(:notice, :signed_in)
      sign_in(resource_name, resource)
      respond_with resource, location: after_sign_in_path_for(resource)
    else
      redirect_back fallback_location: new_user_session_path, alert: 'Invalid credentials.'
    end
  end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
    # devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
    # params.require(:user).permit(:name, :password)
  # end

  private

  def user_params
    params.require(:user).permit(:email, :password)
  end

end
