require 'ranking'

class Dashboard::ScoresController < Dashboard::BaseController
  before_action :find_match, only: %i[ edit destroy ]
  before_action :find_score, only: %i[ update ]
  after_action :calculate_ranking, only: %i[ create update]

  def index
    # @matches = current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game).where.not(preload_games: true)
  end

  # def create
  #   @match = Match.find(params[:match_result][:match_id])
  #   @score = @match.build_match_result(score_params)
  #   if @score.save
  #     redirect_to dashboard_scores_path
  #   end
  # end

  def edit
    if @match.match_result.present?
      @score = @match.match_result
      @score.match
    else
      @score = @match.build_match_result
      @score.match
    end
    unless policy(@score).edit?
      flash[:error] = "You are not authorized."
      return redirect_back fallback_location: root_path
    end
    if policy(@score).edit? && @match&.game&.preload_games?
      flash[:error] = "You are not authorized."
      return redirect_back fallback_location: root_path
    end
  end

  def update
    if policy(@score).update?
      if @match&.game&.preload_games?
        flash[:error] = "You are not authorized."
        return redirect_back fallback_location: root_path
      end
      if @score.match.game.sport.sport_type == 3
        data_hash = {}
        data_arr = []
        params[:player].each do |player|
          data_hash['player_id'] = player[0]
          data_hash['actual_points_awarded'] = player[1]
          data_arr << { 'player_id' => data_hash['player_id'], 'actual_points_awarded' => data_hash['actual_points_awarded'] }
        end
        if data_arr.count == @score.type_three_details.count
          data_arr.each do |player|
            @score.type_three_details.where(player_id: player['player_id']).update(actual_points_awarded: player['actual_points_awarded'])
          end
        else
          data_arr.each do |player|
            players_ranking = @score.type_three_details.create(player_id: player['player_id'], actual_points_awarded: player['actual_points_awarded'])            
          end
        end
        @score.update(score_params)
        flash[:success] = 'players updated successfully'
        redirect_to dashboard_scores_path

      else
        if @score.update(score_params)
          flash[:success] = 'Score updated successfully'
          redirect_to dashboard_scores_path
        end
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def destroy
    if policy(@score).update?
      if @match.present?
        @match.destroy
        flash[:success] = 'Match deleted successfully'
        redirect_to dashboard_scores_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  private

  def find_match
    @match = Match.find(params[:id])
  end

  def find_score
    @score = MatchResult.find(params[:id])
  end

  def score_params
    params.require(:match_result).permit(:home_team, :away_team, :bat_first, :actual_numbers, match_attributes: [:id, :match_status, :match_time])
  end

  def type_three_params
    params.require(:player).permit(:player_id, :actual_points_awarded)
  end

  def calculate_ranking
    match = @score.match
    if match.predictions.any?
      @predictions = match.predictions.where(payment_status: true).order(:ranking)
      if match.match_status.present?
        @data = Ranking.get_predictions_hash(@predictions, match)
        if @predictions.any?
          if match.game.sport.sport_type == 3 ||  match.game.sport.sport_type == 4
            @calculate = Ranking.calculate_prediction(match.game.sport.sport_type, @data)
          elsif (@data[:result][:score][:home_team] > 0 || @data[:result][:score][:away_team] > 0)
            @calculate = Ranking.calculate_prediction(match.game.sport.sport_type, @data)
          end
        end
      end
      winners = Ranking.inform_winner(@score) if match.match_status == 'match_end'
    end
  end
end
