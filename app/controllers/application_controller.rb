class ApplicationController < ActionController::Base
  include Response
  include Pundit
  def after_sign_in_path_for(resource)
    if resource.role_advertiser?
      stored_location_for(resource) || dashboard_manage_advertise_index_path
    else
      stored_location_for(resource) || dashboard_games_path
    end
  end
end
