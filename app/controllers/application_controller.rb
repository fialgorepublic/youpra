class ApplicationController < ActionController::Base
  include Response
  include Pundit

  def after_sign_in_path_for(resource)
    if resource.role_advertiser?
      stored_location_for(resource) || dashboard_manage_advertise_index_path
    elsif resource.role_super_admin?
      stored_location_for(resource) || dashboard_games_path
    elsif resource.role_organizer?
      stored_location_for(resource) || dashboard_games_path
    elsif resource.role_preload_game_admin?
      stored_location_for(resource) || dashboard_preload_games_path
    else
      stored_location_for(resource) || root_path
    end
  end
end
