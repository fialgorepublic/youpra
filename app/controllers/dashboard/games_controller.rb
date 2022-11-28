class Dashboard::GamesController < Dashboard::BaseController
  before_action :get_match, only: %i[show]
  def index
    # @matches =  current_user.organizer_games.joins(:matches)
    authorize Game
    @matches = policy_scope(Game)
    respond_to do |format|
      format.html
      format.json { render json: GameDatatable.new(params, view_context: view_context) }
    end
  end

  def show
    if policy(@match.game).show?
     return  @match
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def export_csv
    @games = Game.includes(:organizer, :currency, :prize, :sport, matches: [:home_team, :away_team]).references(:matches)
    respond_to do |format|
      format.html
      format.csv { send_data @games.generate_csv }
    end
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
