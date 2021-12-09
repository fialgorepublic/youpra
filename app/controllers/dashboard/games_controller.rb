class Dashboard::GamesController < Dashboard::BaseController
  before_action :get_match, only: %i[show]
  def index
    # @matches =  current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game)
    respond_to do |format|
      format.html
      format.json { render json: GameDatatable.new(params, view_context: view_context) }
    end
  end

  def show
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
      elsif params[:share]
        @match_share = true
        @matches = @game.matches.first
      end
    else
      flash.now[:error] = "You are not authorized."
    end
  end

  private

  def get_match
    @match = Match.find(params[:id])
  end
end
