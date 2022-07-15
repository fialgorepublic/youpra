# frozen_string_literal: true

class Organizers::RegistrationsController < Devise::RegistrationsController
  layout "dashboard"
  before_action :configure_sign_up_params, only: [:create]
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    session["user_return_to"] = new_game_path if request.referrer == new_game_url

    super
  end

  # POST /resource
  def create
    if User.where(email: sign_up_params[:email], role: [1, 2]).exists? || User.where(email: sign_up_params[:email], role: 3, is_registered: true).exists?
      flash[:error] = 'Sorry, user already exist with this email address.'
      @resource = User.new
      @resource.assign_attributes(sign_up_params.slice(:email, :name, :surname, :contact_no, :business_name))
      render :new, locals: { resource: @resource}
    else
      existed_user = User.where(email: sign_up_params[:email], role: 3).first
      if existed_user.present?
        resource = User.find(existed_user.id)
        resource.assign_attributes(sign_up_params)
        resource.is_registered = true
      else
        resource = build_resource(sign_up_params)
      end

      resource.role = 'organizer'
      resource.save
      yield resource if block_given?
      if resource.persisted?
        if resource.active_for_authentication?
          # previous code
          # set_flash_message! :notice, :signed_up
          # sign_up(resource_name, resource)
          # respond_with resource, location: after_sign_up_path_for(resource)
          # updated code
          flash[:notice] = "Please continue to login"
          # sign_up(resource_name, resource)
          respond_with resource, location: new_user_session_path
        else
          set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
          expire_data_after_sign_in!
          respond_with resource, location: after_inactive_sign_up_path_for(resource)
        end
      else
        clean_up_passwords resource
        set_minimum_password_length
        respond_with resource
      end
    end
  end

  # GET /resource/edit
  # def edit
  #   super
  # end

  # PUT /resource
  # def update
  #   super
  # end

  # DELETE /resource
  # def destroy
  #   super
  # end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  # def cancel
  #   super
  # end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :surname, :email, :password, :contact_no, :business_name])
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  # def after_sign_up_path_for(resource)
  #   super(resource)
  # end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end
end
