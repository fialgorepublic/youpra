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

    @game = Game.new
    @game.matches.build
    @game.matches.first.build_home_team
    @game.matches.first.build_away_team
    @game.matches.first.players.build
    @game.matches.first.players.build
    @game.matches.first.players.build
    @game.build_league
    @game.current_step = nil
    @all_sports = Sport.ogp_cog_sports
  end

  def edit
    # authorize HowTo
  end

  def create
    # authorize HowTo

    @game = Game.new(preload_params)
    if @game.save
      flash[:notice] = "Admin preload game was successfully created."
      render :js => "window.location = '#{dashboard_preload_games_path}'"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    # authorize HowTo

    if @game.update(preload_params)
      flash[:notice] = "Admin preload game was successfully created."
      render :js => "window.location = '#{dashboard_preload_games_path}'"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # authorize HowTo

    @game.destroy
    redirect_to dashboard_preload_games_path, notice: "Admin preload game was successfully destroyed."
  end

  private

  def set_preload_game
    @game = Game.find(params[:id])
  end

  private

  def preload_params
    params.require(:game).permit(
      :title, :playing_purpose, :other_contribution, :player_contribution, :sponsor_detail_option, :amount, :how_to_pay, :entry_fee, :prize_split, :tie_prize, :advertise_brand, :sport_id, :currency_id,
      matches_attributes: [
        :id, :start_date, :category, :start_time, :vanue, :duration, :home_team_id, :away_team_id, :local_time_zone_dmc,
        home_team_attributes: [:id, :title, :team_color, :logo, :team_letters],
        away_team_attributes: [:id, :title, :team_color, :logo, :team_letters],
        players_attributes: [:id, :name, :country, :country_flag, :_delete]
      ],
      league_attributes: [:id, :name]
    )
  end
end
