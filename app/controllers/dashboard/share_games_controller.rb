class Dashboard::ShareGamesController < Dashboard::BaseController

  def index
    # @matches = current_user.organizer_games.joins(:matches).where('matches.match_status': nil)
    @matches = policy_scope(Game).where('matches.match_status': nil)
  end

  def get_matches
    @game = Game.find(params[:game_id])
    if policy(@game).get_matches?
      if params[:players].present?
        @players = true
        @match = @game.matches.first.predictions
      elsif params[:score]
        @score = true
        @matches = @game.matches
      elsif params[:advertise]
        @advertise = true
        @matches = @game.matches
      elsif params[:match_detail]
        @match_detail = true
        @matches = @game.matches.first
      end
    else
      flash.now[:error] = "You are not authorized."
    end
  end
end
  