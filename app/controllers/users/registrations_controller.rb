# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  layout "dashboard"
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  def create
  resource = User.new(sign_up_params)
  resource.role = 'advertiser'
  if resource.save
    sign_in(resource)
    redirect_to dashboard_manage_advertise_index_path
  end
  # super
end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end

  private
    def sign_up_params
      params.require(:user).permit(:name, :surname, :email, :password)
    end
end
