class ApplicationController < ActionController::Base
  include Response
  include Pundit
  def after_sign_in_path_for(resource)
    if resource.role_advertiser?
      dashboard_manage_advertise_index_path
    else
      dashboard_games_path
    end
  end
end
