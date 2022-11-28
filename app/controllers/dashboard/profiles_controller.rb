class Dashboard::ProfilesController < Dashboard::BaseController
  before_action :set_user, only: [:edit, :update]

  def edit

  end

  def update
    return redirect_to edit_dashboard_profiles_path, alert: "Password length must be greater than or equal to 6 characters." if user_params[:password].present? && user_params[:password].size < 6
    return redirect_to edit_dashboard_profiles_path, alert: "Password and password confirmation mismatched." if user_params[:password].present? && (user_params[:password] != params[:user][:password_confirmation])

    if @user.update(user_params)
      redirect_to edit_dashboard_profiles_path, notice: "Profile successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :surname, :business_name, :contact_no, :email, :password, :profile_pic)
  end

  def set_user
    @user = current_user
  end
end
