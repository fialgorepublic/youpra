class Dashboard::PreloadGamesController < Dashboard::BaseController
  before_action :set_preload_game, only: %i[ show edit update destroy ]

  def index
    # authorize HowTo

  end

  def show
    # authorize HowTo

  end

  def new
    # authorize HowTo

    @preload_game = PreloadGame.new
    @preload_game.build_league
    @preload_game.players.build
    @preload_game.players.build
    @preload_game.players.build
    @all_sports = Sport.ogp_cog_sports
  end

  def edit
    # authorize HowTo
  end

  def create
    # authorize HowTo

    @preload_game = PreloadGame.new(preload_params)
    if @preload_game.save
      flash[:notice] = "Admin preload game was successfully created."
      render :js => "window.location = '#{dashboard_preload_games_path}'"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    # authorize HowTo

    if @preload_game.update(preload_params)
      flash[:notice] = "Admin preload game was successfully created."
      render :js => "window.location = '#{dashboard_preload_games_path}'"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # authorize HowTo

    @preload_game.destroy
    redirect_to dashboard_preload_games_path, notice: "Admin preload game was successfully destroyed."
  end

  private

  def set_preload_game
    @preload_game = PreloadGame.find(params[:id])
  end

  private

  def preload_params
    params.require(:preload_game).permit(
      :away_team,
      :away_team_color,
      :away_team_letters,
      :away_team_logo,
      :duration,
      :home_team,
      :home_team_color,
      :home_team_letters,
      :home_team_logo,
      :instruction,
      :match_date,
      :match_id,
      :match_time,
      :title,
      :venue,
      players_attributes: [:id, :name, :country, :country_flag, :_delete],
      league_attributes: [:id, :name]
    )
  end
end
