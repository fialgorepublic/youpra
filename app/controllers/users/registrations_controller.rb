# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  layout "dashboard"
  before_action :check_email, only: %i[create]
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

  def update
    if resource.update(sign_up_params)
      flash[:success] = 'Advertiser Updated Successfully'
      redirect_to dashboard_manage_advertise_index_path
    end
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
      params.require(:user).permit(:name, :surname, :business_name, :contact_no, :email, :password, :profile_pic)
    end

    def check_email
      user = User.where(email: params[:user][:email])
      if user.any?
        flash[:error] = 'Email already taken.'
        redirect_to new_user_registration_path
      end
    end
end
