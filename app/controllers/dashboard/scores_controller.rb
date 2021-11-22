require 'ranking'
class Dashboard::ScoresController < Dashboard::BaseController
  before_action :find_match, only: %i[ edit destroy ]
  before_action :find_score, only: %i[ update ]
  after_action :calculate_ranking, only: %i[ create update]
  after_action :inform_winner, only: %i[ update ]
  def index
    @matches = current_user.organizer_games.joins(:matches)
  end

  def create
    @match = Match.find(params[:match_result][:match_id])
    @score = @match.build_match_result(score_params)
    if @score.save
      redirect_to dashboard_scores_path
    end
  end

  def edit
    if @match.match_result.present?
      @score = @match.match_result
      @score.match
    else
      @score = @match.build_match_result
      @score.match
    end
  end

  def update
    if @score.update(score_params)
      flash[:success] = 'Score updated successfully'
      redirect_to dashboard_scores_path
    end
  end

  def destroy
    if @match.present?
      @match.destroy
      flash[:success] = 'Match deleted successfully'
      redirect_to dashboard_scores_path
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
      params.require(:match_result).permit(:home_team, :away_team, :bat_first, match_attributes: [:id, :match_status, :match_time])
    end

    def calculate_ranking
      match = @score.match
      if match.predictions.any?
        @predictions = match.predictions.where(payment_status: true).order(:ranking)
        if match.match_status == 'match_start'
          @data = Ranking.get_predictions_hash(@predictions, match)
          @calculate = Ranking.calculate_prediction(match.game.sport.sport_type, @data) if (@data[:result][:score][:home_team] > 0 || @data[:result][:score][:away_team] > 0) && @predictions.any?
        end
      end
    end

    def inform_winner
      return if @score.match.match_status == 'match_start' || @score.match.match_status.nil?
      ApplicationMailer.winner_email(@score.match).deliver_later if @score.match.predictions.any? && !@score.match.winner_informed?
    end
end
