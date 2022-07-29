# frozen_string_literal: true

class Users::PasswordsController < Devise::PasswordsController
  layout "dashboard"
  # GET /resource/password/new
  # def new
  #   super
  # end

  # POST /resource/password
  # def create
  #   super
  # end

  # def edit
  #   super
  # end

  # PUT /resource/password
  def update
    if reset_params[:password].present? && reset_params[:password_confirmation].present? && reset_params[:reset_password_token].present? && reset_params[:password] == reset_params[:password_confirmation]
      self.resource = resource_class.reset_password_by_token(params[resource_name])
      if resource.errors.blank?
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message(:notice, flash_message) if is_navigational_format?
        sign_in(resource_name, resource)
        return respond_with resource, :location => dashboard_games_path
      end
    elsif reset_params[:password].blank? && reset_params[:password_confirmation].blank?
      flash[:error] = "Please choose a suitable password"
    else
      flash[:error] = "Password did not match"
    end
    redirect_to edit_user_password_path(reset_password_token: reset_params[:reset_password_token])
  end

  # def update
  #   super
  # end

  # protected

  # def after_resetting_password_path_for(resource)
  #   super(resource)
  # end

  # The path used after sending reset password instructions
  # def after_sending_reset_password_instructions_path_for(resource_name)
  #   super(resource_name)
  # end

  private

  def reset_params
    params.require(:user).permit(:reset_password_token, :password, :password_confirmation)
  end

end
