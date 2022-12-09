class GamesController < ApplicationController
  before_action :set_game, only: %i[ show edit update destroy predict invite_user approve_banner check_advertise]
  before_action :set_preloaded_games_param, only: %i[ create ]
  before_action :session_remove_prize_attr, only: %i[ create ]
  after_action :send_advertise_email, only: %i[ pay_now pay_now_eft advertise_paypal_capture_order ]
  before_action :authenticate_user!, only: %i[check_advertise]
  before_action :find_match, only: %i[qr_code_pdf_download]
  def index
    @games = Game.all
  end

  def show; end

  def new
    get_game = Game.find(params[:game_id]) if params[:game_id]
    if get_game
      @game = get_game
      @game.build_advertise
      if @game.sponsor_need_to_pay? && @game.sponsor_payment_status_unpaid?
        @game.current_step = "fourth_sponsor_pay"
      else
        @game.current_step = session[:next_step]
        # @game.current_step = "fifth"
      end
      @plans = Currency.find_by(name: "ZAR")&.plans
    else
      session[:game_params] ||= {}
      @game = Game.new(session[:game_params])
      @game.matches.build unless @game.matches.any?
      @game.matches.first.build_home_team unless @game.matches.first.home_team.present?
      @game.matches.first.build_away_team unless @game.matches.first.away_team.present?
      unless @game.matches.first.players.present?
        @game.matches.first.players.build
        @game.matches.first.players.build
        @game.matches.first.players.build
      end
      @game.build_prize unless @game.prize.present?
      @game.build_advertise
      @game.build_organizer
      @game.build_sponsor
      @game.build_league unless @game.league.present?
      @game.current_step = session[:game]
      @dates = PreloadGame.comming_matches_dates
      @preload_games = PreloadGame.comming_matches
      @preload_games = @preload_games.where(sport_id: params[:sports]) if params[:sports].present?
      @preload_games = @preload_games.where(league_id: params[:league]) if params[:league].present?
      @preload_games = @preload_games.where("home_team ILIKE :search OR away_team ILIKE :search OR venue ILIKE :search", search: "%#{params[:search]}%") if params[:search].present?
      @preload_games = @preload_games.paginate(page: params[:page], per_page: 10)
      # @preload_games = PreloadGame.where(match_date: @dates).where('match_time > ?', DateTime.now).order(:match_time)
      @sports = Sport.sorted.where.not(short_name: nil)
      @all_sports = Sport.ogp_cog_sports
      if session[:selected_sport_id].present?
        @selected_sport_id = session[:selected_sport_id]
        session.delete(:selected_sport_id)
      end
      @leagues = League.preload_leagues
      @currencies = Currency.all
      if @game.current_step == "second"
        if request&.location&.country == "ZA"
          currency = @currencies.where(name: "ZAR").first
        elsif request&.location&.country == "AU"
          currency = @currencies.where(name: "AUD").first
        elsif request&.location&.country == "NZ"
          currency = @currencies.where(name: "NZD").first
        elsif request&.location&.state == "England"
          currency = @currencies.where(name: "GBP").first
        else
          currency = @currencies.where(name: "USD").first
        end
        @selected_currency = currency.id if currency.present?
      end
      # @remote_request = true if @game.current_step == "fourth"
    end
  end

  def custom_new
    session[:selected_sport_id] = params[:sport_id].present? ? params[:sport_id] : nil
    redirect_to new_game_path
  end

  def create
    code = rand(100009...999999)
    @home_logo = set_hame_team_logo(params)
    @away_logo = set_away_team_logo(params)
    @advertise_banner = set_advertise_banner(params)
    if params[:game] && params[:game][:organizer_attributes] && params[:game][:organizer_attributes][:email]
      @organizer = User.where(email: params[:game][:organizer_attributes][:email], role: [1, 2, 3]).first
      if @organizer.present?
        # return redirect_back fallback_location: new_game_path, alert: 'Please use different email.' if @organizer.role_advertiser?
        # password = params[:game][:organizer_attributes][:password]
        # if password.blank? || !@organizer.valid_password?(password)
        #   if request.xhr?
        #     @error = {
        #       type: :password,
        #       message: 'Invalid Password.'
        #     }
        #     return
        #   else
        #     return redirect_back fallback_location: new_game_path, alert: 'Invalid Password.'
        #   end
        # end
      else
        # return redirect_back fallback_location: new_game_path, alert: 'Please first register.'
      end
    end

    session[:game_params].deep_merge!(params[:game].to_unsafe_h) if params[:game]
    if false && current_user.present?
      @game = current_user.organizer_games.new(session[:game_params])
    elsif @organizer.present?
      session[:game_params].delete('organizer_attributes')
      @game = @organizer.organizer_games.new(session[:game_params])
    else
      @game = Game.new(session[:game_params])
      @game.organizer&.role = 3
      @game.organizer&.is_registered = false
    end
    @game.current_step = session[:game]
    set_player_country_logos(@game) if @game.first_step?
    home_logo = get_home_logo(@game, @home_logo, session[:game_params]) if @home_logo
    away_logo = get_away_logo(@game, @away_logo, session[:game_params]) if @away_logo
    advertise_banner = get_advertise_banner(@game, @advertise_banner, session[:game_params]) if @advertise_banner
    if @game.valid?
      if params[:back_button]
        @game.current_step = params[:back_button]
        # else
      elsif @game.current_step == "fourth"
        # if @game.all_valid?
        @game.matches.first.home_team.logo_cache = home_logo if @game.matches&.first&.home_team.present?
        @game.matches.first.away_team.logo_cache = away_logo if @game.matches&.first&.away_team.present?
        # @game.advertise.banner_cache = advertise_banner if advertise_banner.present?
        if @game.save!
          if false && current_user.present?
            # current_user.update(password: code)
            @game.update(organizer: current_user)
            # sign_in(:user, @game.organizer)
          elsif @organizer.present?
            # @organizer.update(password: code)
            @game.update(organizer: @organizer)
            @game.update(organizer_name:organizer_params[:name])
            # @organizer.update(organizer_params)
            #after adding organizer_name in game table
            @organizer.update(email:organizer_params[:email])
            # sign_in(:user, @organizer)
          else
            @game.update(user_id: @game.organizer.id)
            # @game.organizer.update(password: code)
            # sign_in(:user, @game.organizer)
          end
          # create_bank_detail(@game, session[:game_params])
          set_players_for_preloaded_game(@game)
          if params[:commit] == "invite-now"
            @game.advertise_brand = "No"
            @game.save
            @game.current_step = "sixth"
          else
            @game.current_step = "fifth"
          end
        end
        # end
      else
        @game.next_step if @game.current_step == "second" && (@game.playing_purpose_before_type_cast == "each_player_contribute" && @game.player_contribution_before_type_cast == "2")
        @game.next_step if @game.current_step == "second" && (@game.playing_purpose_before_type_cast == "fun")
        @game.next_step
      end
      if @game.new_record? && @game.current_step == "fourth"
        unless @game.sponsor.present? || @game.organizer.present?
          @game.build_organizer
          @game.build_sponsor
        end
      end
      session[:game] = @game.current_step
    end
    if @game.new_record?
      redirect_to new_game_path
    else
      session[:next_step] = session[:game]
      session[:game] = session[:game_params] = nil
      # @game.next_step
      ApplicationMailer.game_detail(@game, code).deliver_later
      if request.xhr?
        render :js => "window.location = '#{new_game_path(game_id: @game.id)}'"
      else
        redirect_to new_game_path(game_id: @game.id)
      end
    end
  end

  def update
    if params[:email].present?
      match = @game.matches.first
      ApplicationMailer.invite_link(match, params[:email], request.base_url).deliver_later
      flash[:success] = 'Invitation link sent successfully'
      return redirect_to invite_user_game_path(@game.id)
    end
    respond_to do |format|
      if @game.update(game_params)
        format.html { redirect_to invite_user_game_path(@game.id) }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @game.errors, status: :unprocessable_entity }
      end
    end
  end

  def upload_players
    @game = Game.new
    @game.matches.build
    xlsx = Roo::Spreadsheet.open(params[:file])
    return json_response(false, "Oops, Maximum Player allowed is 200") unless (3..200).include?(xlsx.count)

    xlsx.each_with_index do |value, index|
      if index != 0
        player = @game.matches.first.players.build
        player.name = value[0]
        player.country = value[1]
      end
    end
  end

  def invite_user
    @game.current_step = "sixth"
  end

  def destroy
    @game.destroy
    respond_to do |format|
      format.html { redirect_to games_url, notice: "Game was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  def filter_game
    @preload_games = PreloadGame.comming_matches
    if filter_params[:clear] == "false"
      if filter_params[:sports].present?
        @preload_games = @preload_games.where(sport_id: filter_params[:sports])
        @leagues = League.preload_leagues.where(sport_id: filter_params[:sports])
        if filter_params[:league].present? && @leagues.where(id: filter_params[:league]).present?
          @preload_games = @preload_games.where(league_id: filter_params[:league])
          @selected_league = filter_params[:league]
        end
      else
        @leagues = League.preload_leagues
        if filter_params[:league].present?
          @preload_games = @preload_games.where(league_id: filter_params[:league])
          @selected_league = filter_params[:league]
        end
      end
      @preload_games = @preload_games.where("home_team ILIKE :search OR away_team ILIKE :search OR venue ILIKE :search", search: "%#{filter_params[:search]}%") if filter_params[:search].present?
    else
      @leagues = League.preload_leagues
      @clear_all = true
    end
    @selected_league = @leagues.first.id if @selected_league.blank? && @leagues.count == 1
    @preload_games = @preload_games.paginate(page: params[:page], per_page: 10)
  end

  def share_link
    @match_id = params[:match_id]
  end

  def check_email
    @user = User.search_organizer(params[:email].downcase, params[:organizer])
    render :json => { email_exists: @user.present? }
  end

  def pay_now
    if params[:game][:advertise_brand].downcase == "yes"
      game = Game.find(params[:game_id])
      if game.present?
        begin
          ActiveRecord::Base.transaction do
            if game.update(pay_now_params)
              total_charge = game.advertise.plan.total_charge
              if total_charge
                response = Payment::Yoco.charge_request(yoco_request_token, total_charge)
                if response
                  response_code = response.code
                  if response_code == "201"
                    begin
                      payment_r_params = {}
                      payment_r_params[:details] = {}
                      response_body = JSON.parse(response.body, symbolize_names: true)

                      payment_r_params[:request_for] = 1 # advertise
                      payment_r_params[:request_source] = 0 # yoco
                      payment_r_params[:is_used] = true
                      payment_r_params[:order_id] = response_body[:id]
                      payment_r_params[:details][:yoco_request_id] = yoco_request_token
                      payment_r_params[:details][:yoco_response_id] = response_body[:id]
                      payment_r_params[:details][:yoco_detail] = response_body.as_json

                      payment_request = game.payment_requests.build(payment_r_params)
                      payment_request.save

                      payment = game.advertise.build_payment(payment_status: 1, payment_request_id: payment_request.id)

                      if payment.save
                        @send_advertise_email_game_id = game.id
                        @send_advertise_email_type = "yoco"
                        flash[:success] = 'Your banner advert / image has been submitted for approval. It will be loaded to your competition once approved. Check your email.'
                      else
                        puts "info: error => Oops failed to process payment."
                      end
                    rescue
                      puts "info: error => Oops, payment successful on yoco but failed to save in system."
                      if params[:request_from] == 'organizer'
                        return json_response(true, "Payment successfully created.", { redirect_url: dashboard_manage_advertise_index_path(pre_selected: game.id) })
                      else
                        return json_response(true, "Payment successfully created.", { redirect_url: invite_user_game_path(game) })
                      end
                    end
                    if params[:request_from] == 'organizer'
                      return json_response(true, "Payment successfully created.", { redirect_url: dashboard_manage_advertise_index_path(pre_selected: game.id) })
                    else
                      return json_response(true, "Payment successfully created.", { redirect_url: invite_user_game_path(game) })
                    end
                  else
                    raise "Oops something went wrong on YOCO."
                  end
                else
                  raise "Oops something went wrong on YOCO."
                end
              else
                raise "Invalid charge amount."
              end
            else
              raise "Failed to updated object."
            end
          end
        rescue => e
          return json_response(false, (e&.message || "Oops, something went wrong."))
        end
      else
        return json_response(false, "Oops, object not found.")
      end
    else
      json_response(false, "Please select advertise tab.")
    end
  end

  def pay_now_eft
    if pay_now_params[:advertise_brand].downcase == "yes"
      game = Game.find(params[:game_id])
      if game.present?
        begin
          ActiveRecord::Base.transaction do
            if game.update(pay_now_params)
              payment_r_params = {}
              payment_r_params[:details] = {}
              payment_r_params[:request_for] = 1 # advertise
              payment_r_params[:request_source] = 2 # eft
              payment_r_params[:is_used] = true
              payment_r_params[:order_id] = DateTime.current.to_f.to_s

              payment_request = game.payment_requests.build(payment_r_params)
              payment_request.save!

              payment = game.advertise.build_payment(payment_status: 0, payment_request_id: payment_request.id)

              if payment.save
                @send_advertise_email_game_id = game.id
                @send_advertise_email_type = "eft"
                flash[:success] = 'Your banner advert / image has been submitted for approval. It will be loaded to your competition once approved. Check your email.'
                if params[:request_from] == 'organizer'
                  return json_response(true, "Payment successfully created.", { redirect_url: dashboard_manage_advertise_index_path(pre_selected: game.id) })
                else
                  return json_response(true, "Payment successfully created.", { redirect_url: invite_user_game_path(game) })
                end
              else
                raise "Oops failed to save record."
              end
            else
              raise "Failed to updated object."
            end
          end
        rescue => e
          return json_response(false, (e&.message || "Oops, something went wrong."))
        end
      else
        return json_response(false, "Oops, object not found.")
      end
    else
      json_response(false, "Please select advertise tab.")
    end
  end

  def advertise_paypal_create_order
    if params[:game][:advertise_brand].downcase == "yes"
      game = Game.find(params[:game_id])
      if game.present?
        game.assign_attributes(pay_now_params)
        if game.valid?
          total_charge = game.advertise&.plan&.total_charge
          currency = game.advertise&.plan&.currency&.name
          if total_charge.present? && currency.present?
            co_response = Payment::PaypalCheckout.new.create_order(total_charge, currency, true)
            if co_response.present?
              puts "info: success co_response => #{co_response.inspect}"
              if co_response.status_code == 201
                data = {}
                data[:details] = {}
                data[:is_used] = false
                data[:order_id] = co_response.result&.id
                data[:request_for] = 1 # advertise
                data[:request_source] = 1 # paypal
                data[:details][:advertise_details] = pay_now_params.as_json
                data[:details][:order_details] = co_response.as_json
                checkout_request = game.payment_requests.build(data)
                if checkout_request.save
                  puts "info: success => checkout_request created #{checkout_request}."
                  return json_response(true, "Successful", { order_id: checkout_request.order_id })
                else
                  puts "info: error => checkout_request validation #{checkout_request.errors}."
                  return json_response(false, "Oops, something went wrong.")
                end
              end
              puts "info: error => co_response.status_code != 201."
              return json_response(false, "Oops, something went wrong on paypal.")
            else
              puts "info: error => Something went wrong in Paypal create_order request."
              return json_response(false, "Oops, something went wrong on paypal.")
            end
          else
            return json_response(false, "Invalid charge amount.")
          end
        else
          return json_response(false, "Failed to updated object.")
        end
      else
        return json_response(false, "Oops, object not found.")
      end
    else
      json_response(false, "Please select advertise tab.")
    end
  end

  def advertise_paypal_capture_order
    begin
      ActiveRecord::Base.transaction do
        if paypal_order_id.present?
          payment_request = PaymentRequest.find_by(order_id: paypal_order_id)
          # pay_req_able is Game model here.
          if payment_request.pay_req_able&.advertise.blank?
            if payment_request.is_used == false
              payment_request.is_used = true
              payment_request.save
              game = payment_request.pay_req_able
              request_details = payment_request.details.with_indifferent_access
              game.update(advertise_brand: request_details[:advertise_details][:advertise_brand])
              advertise = game.build_advertise(request_details[:advertise_details][:advertise_attributes])
              advertise.banner = params[:banner] if params[:banner].present?
              payment = advertise.build_payment(payment_status: 1, payment_request_id: payment_request.id)
              if payment.save
                capture_response = Payment::PaypalCapture.new.capture_order(paypal_order_id)
                if capture_response.present?
                  flash[:success] = 'Your banner advert / image has been submitted for approval. It will be loaded to your competition once approved. Check your email.'
                  @send_advertise_email_game_id = game.id
                  @send_advertise_email_type = "paypal"
                  if params[:request_from] == 'organizer'
                    return json_response(true, "Payment process successfully.", { redirect_url: dashboard_manage_advertise_index_path(pre_selected: game.id) })
                  else
                    return json_response(true, "Payment process successfully.", { redirect_url: invite_user_game_path(game) })
                  end
                else
                  raise "Oops, something went wrong on paypal."
                end
              else
                raise "Oops, failed to save payment."
              end
            else
              raise "Invalid order ID."
            end
          else
            raise "Advertise already present."
          end
        else
          raise "Invalid order ID."
        end
      end
    rescue => e
      return json_response(false, e&.message || "Oops, something went wrong.")
    end
  end

  def sponsor_yoco
    game = Game.find(params[:id])
    begin
      ActiveRecord::Base.transaction do
        total_charge = game.amount
        if total_charge
          response = Payment::Yoco.charge_request(yoco_request_token, total_charge)
          if response
            response_code = response.code
            if response_code == "201"
              begin
                pr_params = {}
                pr_params[:details] = {}
                response_body = JSON.parse(response.body, symbolize_names: true)

                pr_params[:request_for] = 2 # sponsor
                pr_params[:request_source] = 0 # yoco
                pr_params[:is_used] = true
                pr_params[:order_id] = response_body[:id]
                pr_params[:details][:yoco_request_id] = yoco_request_token
                pr_params[:details][:yoco_response_id] = response_body[:id]
                pr_params[:details][:yoco_detail] = response_body.as_json

                payment_request = game.sponsor.payment_requests.build(pr_params)
                payment_request.save

                payment = game.sponsor.build_payment(payment_status: 1, payment_request_id: payment_request.id)

                if payment.save
                  flash[:success] = 'Payment successful.'
                else
                  puts "info: error => Oops failed to process payment."
                end
              rescue
                return json_response(true, "Payment process successfully.", { redirect_url: new_game_path(game_id: game.id) })
              end
              return json_response(true, "Payment process successfully.", { redirect_url: new_game_path(game_id: game.id) })
            else
              raise "Oops something went wrong on YOCO."
            end
          else
            raise "Oops something went wrong on YOCO."
          end
        else
          raise "Invalid charge amount."
        end
      end
    rescue => e
      return json_response(false, (e&.message || "Oops, something went wrong."))
    end
  end

  def sponsor_paypal_create_order
    game = Game.find(params[:id])
    total_charge = game.amount
    currency = game&.currency&.name
    if total_charge.present? && currency.present?
      response = Payment::PaypalCheckout.new.create_order(total_charge, currency)
      if response.present?
        if response.status_code == 201
          data = {}
          data[:details] = {}
          data[:is_used] = false
          data[:order_id] = response.result&.id
          data[:request_for] = 2 # sponsor
          data[:request_source] = 1 # paypal
          data[:details][:order_details] = response.as_json
          checkout_request = game.sponsor.payment_requests.build(data)
          if checkout_request.save
            return json_response(true, "Successful", { order_id: checkout_request.order_id })
          else
            return json_response(false, "Oops, something went wrong.")
          end
        end
        return json_response(false, "Oops, something went wrong on paypal.")
      else
        return json_response(false, "Oops, something went wrong on paypal.")
      end
    else
      json_response(false, "Invalid amount.")
    end
  end

  def sponsor_paypal_capture_order
    begin
      ActiveRecord::Base.transaction do
        if paypal_order_id.present?
          request = PaymentRequest.find_by(order_id: paypal_order_id)
          # pay_req_able is User model here.
          if request.pay_req_able&.sponsor&.sponsor_payment_status_unpaid?
            if request.is_used == false
              request.is_used = true
              request.save
              sponsor = request.pay_req_able
              game = sponsor.sponsor
              payment = sponsor.build_payment(payment_status: 1, payment_request_id: request.id)
              if payment.save
                capture_response = Payment::PaypalCapture.new.capture_order(paypal_order_id)
                if capture_response.present?
                  flash[:success] = 'Payment successful.'
                  return json_response(true, "Payment process successfully.", { redirect_url: new_game_path(game_id: game.id) })
                else
                  raise "Oops, something went wrong on paypal."
                end
              else
                raise "Oops, failed to save payment."
              end
            else
              raise "Invalid order ID."
            end
          else
            raise "Oops, something went wrong."
          end
        else
          raise "Invalid order ID."
        end
      end
    rescue => e
      return json_response(false, e&.message || "Oops, something went wrong.")
    end
  end

  def approve_banner
    if params[:approved] == 'true'
      if @game.advertise.update(approved: true)
        flash[:success] = 'Banner is approved'
      else
        flash[:error] = 'Oops, something sent wrong'
      end
    elsif params[:approved] == 'false'
      if @game.advertise.update(approved: false)
        flash[:success] = 'Banner is declined'
      else
        flash[:error] = 'Oops, something sent wrong'
      end
    else
      flash[:error] = 'Oops, something sent wrong'
    end
    redirect_to dashboard_manage_advertise_index_url(pre_selected: @game.id)
  end

  # def check_advertise
  #   unless policy(@game).check_advertise?
  #     flash[:error] = "You are not authorized."
  #     redirect_to root_path
  #   end
  # end

  def reset_session
    if Game.game_reset_able?(session["game"].blank? ? 'first' : session["game"]).present?
      session[:game_params] = nil
      session[:game] = nil
      sign_out current_user if current_user.present?
      redirect_to new_game_path
    end
  end

  def advertise_plans
    if params[:plan] == "USD"
      @plans = Currency.find_by(name: "USD")&.plans
    else
      @plans = Currency.find_by(name: "ZAR")&.plans
    end
  end

  def send_advertise_email
    if @send_advertise_email_game_id.present? && @send_advertise_email_type.present?
      begin
        ApplicationMailer.with(game_id: @send_advertise_email_game_id, base_url: request.base_url).approve_banner.deliver_later
        ApplicationMailer.with(game_id: @send_advertise_email_game_id).banner_invoice.deliver_later
        if @send_advertise_email_type == "eft"
          ApplicationMailer.with(game_id: @send_advertise_email_game_id).eft_payment_detail.deliver_later
        end
      rescue
        puts "info: error => failed to send emails eft_payment_detail."
      end
    end
  end

  def qr_code_pdf_download
    @game = @match.game
    respond_to do |format|
      format.pdf do
        render pdf: "Prediction Invite",
        page_size: "A4",
        template: "games/qr_code_pdf_download.html.erb",
        layout: "pdf.html",
        orientation: "Portrait",
        lowquality: true,
        zoom: 1,
        dpi: 75
      end
    end
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end

  def game_params
    params.
      require(:game).
      permit(:title, :playing_purpose, :other_contribution, :player_contribution, :sponsor_detail_option, :amount, :how_to_pay, :entry_fee, :prize_split, :tie_prize, :advertise_brand, :sport_id, :currency_id,
             matches_attributes: [:id, :start_date, :category, :start_time, :vanue, :duration, :home_team_id, :away_team_id, :local_time_zone_dmc, :instruction, :number, home_team_attributes: [:id, :title, :team_color, :logo, :team_letters], away_team_attributes: [:id, :title, :team_color, :logo, :team_letters], players: [:name, :country, :country_flag, :_delete]],
             sponsor_attributes: [:id, :name, :surname, :email, :contact_no],
             organizer_attributes: [:id, :name, :surname, :email, :contact_no],
             league_attributes: [:name],
             prize_attributes: [:id, :split_type, :tie_type, :tie_note, :game_id, split_detail: []], advertise_attributes: [:id, :business_name, :plan_id, :vat_no, :competation_name, :logo, :website, :further_detail])
  end

  def organizer_params
    params.require(:game).require(:organizer_attributes).permit(:name, :surname, :email, :contact_no, :password, :business_name, :competation_name)
  end
  def pay_now_params
    params.require(:game).permit(:advertise_brand, advertise_attributes: [:business_name, :vat_no, :competation_name, :website, :further_detail, :plan_id, :banner])
  end

  def yoco_request_token
    params.permit(:yoco_request_id)[:yoco_request_id]
  end

  def filter_params
    params.permit(:search, :sports, :league, :clear)
  end

  def paypal_order_id
    return nil if params[:order_id].blank?

    params[:order_id]
  end

  def find_match
    @match = Match.find params[:match_id]
  end

  def set_preloaded_games_param
    if params[:game] && params[:game][:preload_games] == "true" && !params[:back_button]
      preload_game = PreloadGame.find(params[:game][:preload_game_id])
      
      if params[:sport_type].present? && params[:sport_type] == '3'
        # players_data = {}
        # data = []
        # players = preload_game.players
        # players.each_with_index do |player, index|
        #   players_data['players_data'] =  {'name' => player.name, player_id: player.player_id}
        #   data << players_data['players_data']
        # end
        params[:game][:league_attributes] = {}
        params[:game][:league_attributes][:name] = preload_game.league.name
        # params[:game][:matches_attributes][:"0"].merge!(players_attributes: data)
        params[:game]&.[](:matches_attributes)&.[](:"0")&.delete(:home_team_attributes)
        params[:game]&.[](:matches_attributes)&.[](:"0")&.delete(:away_team_attributes)
        params[:game]&.[](:matches_attributes)&.[](:"0")&.delete(:players_attributes)
      else
        params[:game]&.[](:matches_attributes)&.[](:"0")&.delete(:players_attributes)
        params[:game][:matches_attributes][:"0"][:home_team_attributes][:title] = preload_game.home_team
        params[:game][:matches_attributes][:"0"][:home_team_attributes][:team_letters] = preload_game.home_team_letters.present? ? preload_game.home_team_letters : preload_game.home_team[0..1].upcase
        params[:game][:matches_attributes][:"0"][:home_team_attributes][:team_color] = preload_game.home_team_color
        params[:game][:matches_attributes][:"0"][:home_team_attributes][:logo] = preload_game.home_team_logo
        params[:game][:matches_attributes][:"0"][:away_team_attributes][:logo] = preload_game.away_team_logo
        params[:game][:matches_attributes][:"0"][:away_team_attributes][:title] = preload_game.away_team
        params[:game][:matches_attributes][:"0"][:away_team_attributes][:team_letters] = preload_game.away_team_letters.present? ? preload_game.away_team_letters : preload_game.away_team[0..1].upcase
        params[:game][:matches_attributes][:"0"][:away_team_attributes][:team_color] = preload_game.away_team_color
      end
      params[:game][:matches_attributes][:"0"][:start_time] = preload_game.match_time
      params[:game][:matches_attributes][:"0"][:start_date] = preload_game.match_date
      params[:game][:matches_attributes][:"0"][:duration] = preload_game.duration
      params[:game][:matches_attributes][:"0"][:instruction] = preload_game.instruction
      params[:game][:matches_attributes][:"0"][:vanue] = preload_game.venue
      params[:game][:sport_id] = preload_game.sport.id if preload_game.sport&.id.present?
    else
      ActiveRecord::SessionStore::Session.serializer = :json if params['game'] && params['game']['matches_attributes'] && params['game']['matches_attributes']["0"] && params[:game][:matches_attributes]["0"]["players_attributes"]
      params[:game][:matches_attributes][:"0"][:home_team_attributes][:logo] = nil if params['game'] && params['game']['matches_attributes'] && params['game']['matches_attributes']["0"] && params['game']['matches_attributes']["0"]['home_team_attributes'] && params['game']['matches_attributes']["0"]['home_team_attributes']['logo'].blank?
      params[:game][:matches_attributes][:"0"][:away_team_attributes][:logo] = nil if params['game'] && params['game']['matches_attributes'] && params['game']['matches_attributes']["0"] && params['game']['matches_attributes']["0"]['away_team_attributes'] && params['game']['matches_attributes']["0"]['away_team_attributes']['logo'].blank?
    end
  end

  def create_bank_detail(game, params)
    game.organizer.create_bank_detail(name: params['bank_name'], branch: params['bank_branch'], account_no: params['bank_account_number'], references: params['bank_reference'], account_name: params['bank_account_name'], others: params['bank_others']) if params['bank_account_number']
  end

  def set_hame_team_logo(params)
    if params[:game] && params[:game][:matches_attributes] && params[:game][:matches_attributes]['0'] && params[:game][:matches_attributes]['0'][:home_team_attributes] && params[:game][:matches_attributes]['0'][:home_team_attributes]['logo'] && !params[:game][:matches_attributes]['0'][:home_team_attributes]['logo'].is_a?(String)
      @home_logo = params[:game][:matches_attributes]['0'][:home_team_attributes]['logo']
      params[:game][:matches_attributes]['0'][:home_team_attributes].delete(:logo)
    end
  end

  def set_away_team_logo(params)
    if params[:game] && params[:game][:matches_attributes] && params[:game][:matches_attributes]['0'] && params[:game][:matches_attributes]['0'][:away_team_attributes] && params[:game][:matches_attributes]['0'][:away_team_attributes]['logo'] && !params[:game][:matches_attributes]['0'][:away_team_attributes]['logo'].is_a?(String)
      @away_logo = params[:game][:matches_attributes]['0'][:away_team_attributes]['logo']
      params[:game][:matches_attributes]['0'][:away_team_attributes].delete(:logo)
    end
  end

  def set_advertise_banner(params)
    if params[:game] && params[:game][:advertise_attributes] && params[:game][:advertise_attributes][:banner] && !params[:game][:advertise_attributes][:banner].is_a?(String)
      @advertise_banner = params[:game][:advertise_attributes][:banner]
      params[:game][:advertise_attributes].delete(:banner)
    end
  end

  def set_player_country_logos(game)
    if game.preload_games.blank? && game.sport&.sport_type == 3
      players_attributes = session.as_json.dig('game_params', 'matches_attributes', '0', 'players_attributes')
      (players_attributes || []).each do |key, value|
        player = game.matches.first.players.build
        player.country_flag = params[:game][:matches_attributes]['0'][:players_attributes]["#{key}"][:country_flag]
        session['game_params']['matches_attributes']['0']['players_attributes']["#{key}"]['country_flag'] = player.country_flag_cache
      end
    end
  end

  def set_players_for_preloaded_game(game)
    if game.preload_games && game.sport&.sport_type == 3
      players = game.preload_game&.players
      if players.present?
        players.each_with_index do |player|
          player_param = { name: player.name, player_id: game.preload_game&.is_admin_game ? player.id : player.player_id }
          new_player = game.matches.first&.players&.create(player_param)
          if !player.player_image.file.nil?
            new_player.player_image = player.player_image
            new_player.save!
          end
        end
      end
    end
  end

  def get_home_logo(game, home_logo, session)
    game.matches.first.home_team.logo = home_logo
    session['matches_attributes']['0']['home_team_attributes']['logo'] = game.matches.first.home_team.logo_cache
  end

  def get_away_logo(game, away_logo, session)
    game.matches.first.away_team.logo = away_logo
    session['matches_attributes']['0']['away_team_attributes']['logo'] = game.matches.first.away_team.logo_cache
  end

  def get_advertise_banner(game, advertise_banner, session)
    game.advertise.banner = @advertise_banner
    session["advertise_attributes"]["banner"] = game.advertise.banner_cache
  end

  def session_remove_prize_attr
    # if params[:remove_prize_attributes].present? && params[:remove_prize_attributes].downcase == "true"
    #   session['game_params']['prize_attributes']['split_detail'] = {} if session['game_params'].present? && session['game_params']['prize_attributes'].present?
    # end
  end

  def remove_extra_params_for_preload_game
  end
end
