class Dashboard::BaseController < ApplicationController
  include Pundit
  before_action :authenticate_user!
  layout 'dashboard'
end
