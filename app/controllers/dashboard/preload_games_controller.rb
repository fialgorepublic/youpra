class Dashboard::PreloadGamesController < Dashboard::BaseController
  before_action :set_preload_game, only: %i[ show edit update destroy toggle_status score save_score ]

  def index
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    respond_to do |format|
      format.html
      format.json { render json: PreloadGameDatatable.new(params, view_context: view_context) }
    end
  end

  def show
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

  end

  def new
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @preload_game = PreloadGame.new
    @preload_game.build_league
    @preload_game.players.build
    @preload_game.players.build
    @preload_game.players.build
    @all_sports = Sport.sorted.where.not(short_name: nil)
  end

  def edit
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy
  end

  def create
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @preload_game = PreloadGame.new(preload_params)
    @preload_game.is_admin_game = true
    @preload_game.title = @preload_game.fetch_title
    @preload_game.match_time = ActiveSupport::TimeZone[params[:preload_game][:local_time_zone_dmc]].parse("#{params[:preload_game][:match_date]} #{params[:preload_game][:match_time]}").utc

    if params[:commit] == "Approve & Publish" && @preload_game.save
      flash[:notice] = "Admin preload game was successfully created."
      render js: "window.location = '#{dashboard_preload_games_path}'"
    end
  end

  def update
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    if @preload_game.update(preload_params)
      flash[:notice] = "Admin preload game was successfully created."
      render :js => "window.location = '#{dashboard_preload_games_path}'"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @preload_game.destroy
    redirect_to dashboard_preload_games_path, notice: "Admin preload game was successfully destroyed."
  end

  def toggle_status
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @preload_game.status_unpublished? ? @preload_game.status_published! : @preload_game.status_unpublished!
  end

  def score
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @score = @preload_game&.games&.first&.matches&.first&.match_result
    @score = @preload_game.games.build.matches.build.build_match_result if @score.blank?
  end

  def save_score
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    results = MatchResult.includes(match: :game).joins(match: :game).where("games.preload_game_id = ?", @preload_game.id).distinct
    results.each do |r|
      begin
        r.update(score_params(r.id))
        players_score.each { |p| r.type_three_details.find_or_initialize_by(player_id: r.match.players.where(player_id: p[:player_id]).first.id).update!(actual_points_awarded: p[:actual_points_awarded]) } if @preload_game.sport&.sport_type == 3
        predictions = r.match.predictions.where(payment_status: true).order(:ranking)
        if r.match.match_status.present? && predictions.any?
          Ranking.calculate_prediction(r.match.game.sport.sport_type, Ranking.get_predictions_hash(predictions, r.match))
          Ranking.inform_winner(r) if r.match.match_status == 'match_end'
        end
      rescue
        Rails.logger.info "DEBUG: Error while updating game ##{r.id}"
      end
    end
    redirect_to dashboard_preload_games_path, notice: "Score updated successfully"
  end

  def upload_players
    authorize PreloadGame, policy_class: AdminPreloadGamePolicy

    @preload_game = PreloadGame.new

    xlsx = Roo::Spreadsheet.open(params[:file])
    return json_response(false, "Oops, Maximum Player allowed is 200") unless (3..200).include?(xlsx.count)

    xlsx.each_with_index do |value, index|
      if index != 0
        player = @preload_game.players.build
        player.name = value[0]
        player.country = value[1]
      end
    end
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
      :sport_id,
      players_attributes: [:id, :name, :country, :country_flag, :_delete],
      league_attributes: [:id, :name]
    )
  end

  def score_params(id)
    @score_params = params.require(:match_result).permit(:home_team, :away_team, :bat_first, :actual_number, match_attributes: [:id, :match_status, :match_time]).as_json if @score_params.blank?
    @score_params["match_attributes"]["id"] = id
    @score_params
  end

  def players_score
    @players_score = []
    params[:player]&.each { |p| @players_score << { player_id: p[0], actual_points_awarded: p[1] } } if @players_data.blank?
    @players_score
  end
end
