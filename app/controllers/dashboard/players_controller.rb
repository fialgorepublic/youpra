class Dashboard::PlayersController < Dashboard::BaseController

  def index
    @matches = current_user.games
  end
end
