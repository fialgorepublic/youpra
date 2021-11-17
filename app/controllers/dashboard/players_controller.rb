class Dashboard::PlayersController < Dashboard::BaseController
  before_action :find_player, only: %i[ edit update destroy ]

  def index
    @matches = current_user.organizer_games.joins(:matches)
  end

  def edit; end

  def update
    if @player.update(player_params)
      flash[:success] = 'Player updated successfully'
      redirect_to dashboard_players_path
    end
  end

  def destroy
    if @player.present?
      @player.destroy
      flash[:success] = 'Plalyer deleted successfully'
      redirect_to dashboard_players_path
    end
  end

  private

    def find_player
      @player = Prediction.find(params[:id])
    end

    def player_params
      params.require(:prediction).permit(:home_score, :away_score, :payment_status)
    end
end
