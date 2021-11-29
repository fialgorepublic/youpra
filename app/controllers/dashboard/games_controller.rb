class Dashboard::GamesController < Dashboard::BaseController

  def index
  	@matches = current_user.organizer_games.joins(:matches)
  end

  def get_matches
  	@game = Game.find(params[:game_id])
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
	elsif params[:share]
		@match_share = true
		@matches = @game.matches.first
  	end
  end
end
