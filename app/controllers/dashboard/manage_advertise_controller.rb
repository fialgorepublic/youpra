class Dashboard::ManageAdvertiseController < Dashboard::BaseController
  before_action :find_game, only: %i[edit update change_payment_status]
  before_action :find_match, only: %i[destroy]

  def index
    # @matches = current_user.organizer_games.joins(:matches)
    @matches = policy_scope(Game)
  end

  def edit
    if @game.advertise.present?
      @game.advertise
    else
      @game.build_advertise
    end
    unless policy(@game.advertise).edit?
      flash[:error] = "You are not authorized."
      redirect_back fallback_location: root_path
    end
  end

  def update
    if policy(@game.advertise).update?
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
        return redirect_to dashboard_manage_advertise_index_path
      else
        flash[:error] = "Payment source is not EFT."
        return redirect_back fallback_location: root_path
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
