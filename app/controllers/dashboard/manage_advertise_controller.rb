class Dashboard::ManageAdvertiseController < Dashboard::BaseController
  before_action :find_game, only: %i[new edit update change_payment_status]
  before_action :find_match, only: %i[destroy]

  def index
    # @matches = current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game)
    @pre_selected = params[:pre_selected]
    respond_to do |format|
      format.html
      format.json { render json: AdvertiseDatatable.new(params, view_context: view_context) }
    end
  end

  def new
    if @game&.advertise.blank?
      @plans = Currency.find_by(name: "ZAR")&.plans
      @game.build_advertise
    else
      flash[:error] = "Oops, this game is already advertised."
      return redirect_to dashboard_manage_advertise_index_path(pre_selected: @game.id)
    end
    if [1,2,3].include?(@game.sport.sport_type) && @game.first_match_start_time_passed?
      flash[:error] = "Oops, This match is already started."
      redirect_to dashboard_manage_advertise_index_path(pre_selected: @game.id)
    elsif  @game.sport.sport_type == 4 && @game.matches.first.match_end?
      flash[:error] = "Oops, This competition is ended."
      redirect_to dashboard_manage_advertise_index_path(pre_selected: @game.id)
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
        ApplicationMailer.with(game_id: @game.id, base_url: request.base_url).approve_banner.deliver_later
        @game.advertise.update(advertiser_id: current_user.id) if current_user.role_advertiser?
        flash[:success] = 'Match advertise details successfully updated.'
        redirect_to dashboard_manage_advertise_index_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def destroy
    if policy(@match.game.advertise).destroy?
      if @match.destroy
        flash[:success] = 'Match deleted successfully'
        redirect_to dashboard_manage_advertise_index_path
      end
    else
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def my_advertises
    @matches = policy_scope(Game)
    respond_to do |format|
      format.html
      format.json { render json: AdvertiseDatatable.new(params, view_context: view_context) }
    end
  end

  def change_payment_status
    if policy(@game.advertise).change_payment_status?
      if @game.advertise.payment.payment_request.request_source_eft? && @game.advertise.payment.payment_status_unpaid?
        @game.advertise.payment.payment_status_paid!
        begin
          ApplicationMailer.with(game_id: @game.id).advert_approved.deliver_later
        rescue
          puts "info :error => failed to send email"
        end
        flash[:success] = 'Payment updated successfully'
        return redirect_to dashboard_manage_advertise_index_path(pre_selected: @game.id)
      else
        flash[:error] = "Payment source is not EFT."
        return redirect_to dashboard_manage_advertise_index_path(pre_selected: @game.id)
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
