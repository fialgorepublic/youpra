class Dashboard::PlayersController < Dashboard::BaseController
  before_action :find_player, only: %i[ edit update destroy ]

  def index
    # @matches = current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game)
  end

  def edit
    @prediction = Prediction.find(params[:id])
    unless policy(@player).edit?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def update
    if policy(@player).update?
      if @player.update(player_params)
        flash[:success] = 'Player updated successfully'
        redirect_to dashboard_players_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def destroy
    if policy(@player).destroy?
      if @player.present?
        begin
          ActiveRecord::Base.transaction do
            @player.user.update!(predictor_id: nil)
            @player.destroy!
          end
          flash[:success] = 'Player deleted successfully.'
          redirect_to dashboard_players_path
        rescue
          flash[:error] = "Oops, failed to delete player."
          redirect_back fallback_location: root_path
        end
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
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
