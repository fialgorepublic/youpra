class ApplicationController < ActionController::Base
  include Response
  def after_sign_in_path_for(resource)
    dashboard_games_path
  end
end
