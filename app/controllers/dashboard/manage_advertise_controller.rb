class Dashboard::ManageAdvertiseController < Dashboard::BaseController
  before_action :find_game, only: %i[edit update]
  before_action :find_match, only: %i[destroy]

  def index
    # @matches = current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game)
    respond_to do |format|
      format.html
      format.json { render json: AdvertiseDatatable.new(params, view_context: view_context) }
    end
  end

  def edit
    if @game.advertise.present?
      @game.advertise
      @plans = Currency.find_by(name: "ZAR")&.plans
    else
      @plans = Currency.find_by(name: "ZAR")&.plans
      @game.build_advertise
    end
    unless policy(@game.advertise).edit?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def update
    if @game.advertise.present? ?  policy(@game.advertise).update? :  policy(@game.build_advertise).update?
      if @game.update(advertise_params)
        flash[:success] = 'Match advertise details successfully updated.'
        redirect_to dashboard_manage_advertise_index_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def destroy
    if policy(@game.advertise).destroy?
      if @match.destroy
        flash[:success] = 'Match deleted successfully'
        redirect_to dashboard_manage_advertise_index_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  private

  def find_game
    @game = Game.find(params[:id])
  end

  def find_match
    @match = Match.find(params[:id])
  end

  def advertise_params
    params.
      require(:game).
      permit(:advertise_brand,
             advertise_attributes: [:id, :business_name, :plan_id, :vat_no, :competation_name, :banner, :website, :further_detail])
  end
end
