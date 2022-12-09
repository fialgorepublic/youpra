class PredictionsController < ApplicationController
  before_action :find_match, only: %i[ index create bank_details full_game_detail scores ]
  before_action :check_advertise_plan, only: %i[ create ]
  before_action :find_advertise, only: %i[click_count]
  # before_action :check_predictors, only: %i[ create ]


  def index
    @prediction = @match.predictions.new
    @prediction.build_user
    @predictions = @match.predictions.where(payment_status: true).order(:ranking)
    @advertise_banner = AdvertiseBanner.dynamic_banner

    # Score live status...
    unless @match.show_prediction_form?
      if @match.match_status.nil? || @match.match_start?
        if @match&.game&.preload_games
          if @match.match_time_status.present? && @match.match_timer.present?
            @status = @match.match_time_status
            @timer = @match.match_timer
          else
            @status = 'LIVE'
            if @match&.game&.preload_game&.is_admin_game
              @update_time = false
              @timer = @match.match_time || 0
            else
              @update_time = false
              @timer = @match.started_time_in_min || 0
            end
          end
        else
          @status = 'LIVE'
          @update_time = false
          @timer = @match.match_time || @match.started_time_in_min || 0
        end
      else
        @status = 'FT'
      end
    end
  end

  def new
    unless @match.match_start? || (@match.game.sport.sport_type == 4 && @match.start_time < Time.now)
      flash[:info] = 'The game has started. You can not predict anymore.'
      redirect_to match_predictions_path
    end
    @prediction = @match.predictions.new
    @prediction.build_user
  end

  def create
    return json_response(false, "Sorry, match started.", { type: 2 }) if DateTime.current > @match.start_time
    return json_response(false, "Sorry, you have already predicted on this match.", { type: 3, prediction_id: @match.predictions.where(user_id: @match.predictors.where(email: prediction_params[:user_attributes][:email]).first).first.id}) if @match.predictors.where(email: prediction_params[:user_attributes][:email]).present?

    base_url = request.base_url
    @prediction = @match.predictions.new(prediction_params)
    @prediction.predicted(params[:prediction][:home_score].to_i, params[:prediction][:away_score].to_i)
    if yoco_request_token.present?
      begin
        ActiveRecord::Base.transaction do
          # if @prediction.save
          if @match.game&.amount.present?
            total_charge = @match.game.amount
            if total_charge
              response = Payment::Yoco.charge_request(yoco_request_token, total_charge)
              if response.present?
                if response.code == "201"
                  begin
                    payment_r_params = {}
                    payment_r_params[:details] = {}
                    response_body = JSON.parse(response.body, symbolize_names: true)

                    payment_r_params[:request_for] = 0 # prediction
                    payment_r_params[:request_source] = 0 # yoco
                    payment_r_params[:is_used] = true
                    payment_r_params[:order_id] = response_body[:id]
                    payment_r_params[:details][:yoco_request_id] = yoco_request_token
                    payment_r_params[:details][:yoco_response_id] = response_body[:id]
                    payment_r_params[:details][:yoco_detail] = response_body.as_json

                    payment_request = @match.payment_requests.build(payment_r_params)
                    payment_request.save

                    payment = @prediction.build_payment(payment_status: 1, payment_request_id: payment_request.id)
                    payment.save
                    @prediction.user.update(predictor_id: @match.id)
                    puts "+++++++++++++++++++Done+++++++++++++++++++"
                    # flash[:success] = 'Your prediction has been submitted. Lookout for email confirmation'
                    begin
                      ApplicationMailer.user_prediction(@match, @prediction, base_url).deliver_later
                    rescue
                      puts "info error: failed to send email."
                    end
                    # return redirect_to root_path
                    return json_response(true, "Your prediction has been submitted. Lookout for email confirmation", { redirect_url: root_url, type: 4, prediction_id: @prediction.id })
                  rescue
                    puts "info error: Oops, payment successful on yoco but failed to save in system."
                    # return redirect_to root_path
                    return json_response(false, "Oops, something went wrong.", { type: 2 })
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
            raise "Oops, invalid charge."
          end
          # else
          #   raise "Oops, something went wrong."
          # end
        end
      rescue => e
        return json_response(false, (e&.message || "Oops, something went wrong."), type: 2)
      end
    elsif paypal_request?
      if @prediction.valid?
        if @match.game&.amount.present?
          total_charge = @match.game.amount
          if total_charge
            if !@match.payment_currency_is_zar?
              co_response = Payment::PaypalCheckout.new.create_order(total_charge, @match&.game&.currency&.name, true)
              if co_response.present?
                puts "info: success prediction"
                if co_response.status_code == 201
                  data = {}
                  data[:details] = {}
                  data[:is_used] = false
                  data[:order_id] = co_response.result&.id
                  data[:request_for] = 0 # prediction
                  data[:request_source] = 1 # paypal
                  data[:details][:predictor_email] = @prediction&.user&.email
                  data[:details][:prediction_detail] = prediction_params.as_json
                  data[:details][:checkout_request_detail] = co_response.as_json
                  payment_request = @match.payment_requests.build(data)
                  if payment_request.save
                    puts "info: success => payment_request created #{payment_request}."
                    return json_response(true, "Successful", { paypal_response: co_response, type: 1 })
                  else
                    puts "info: error => payment_request validation #{payment_request.errors}."
                    return json_response(false, "Oops, something went wrong.", { type: 2 })
                  end
                end
                puts "info: error => co_response.status_code != 201."
                return json_response(false, "Oops, something went wrong on paypal.", { type: 2 })
              else
                puts "info: error => Something went wrong in Paypal create_order request."
                return json_response(false, "Oops, something went wrong on paypal.", { type: 2 })
              end
            else
              puts "info: error => match currency is ZAR."
              return json_response(false, "ZAR is not allowed in Paypal.", { type: 2 })
            end
          else
            puts "info: error => Invalid charge amount."
            return json_response(false, "Oops, invalid charge amount.", { type: 2 })
          end
        else
          puts "info: error => Oops, invalid charge."
          return json_response(false, "Oops, invalid charge.", { type: 2 })
        end
      else
        puts "info: error => prediction object is not valid #{prediction_params}."
        return json_response(false, "Oops, invalid fields.", { type: 2 })
      end
    else
      if !@match.payment_required_for_prediction?
        if @prediction.save
          @prediction.user.update(predictor_id: @match.id)
          if @match.game.pay_option == "Players pay into organiser’s bank account and organiser pays the winner(s)"
            @prediction.update(payment_status: false)
            # flash[:success] = 'Pay in organizer account to view your prediction on leaderboard'
            ApplicationMailer.leaderboard_link(@match, @prediction, base_url).deliver_later rescue ''
            # return redirect_to bank_details_match_predictions_path(@match.link_code)
            return json_response(true, "Pay in organizer account to view your prediction on leaderboard", { redirect_url: bank_details_match_predictions_url(@match.link_code), type: 4, prediction_id: @prediction.id })
          else
            # flash[:success] = 'Your prediction has been submitted. Lookout for email confirmation'
            ApplicationMailer.user_prediction(@match, @prediction, base_url).deliver_later rescue ''
            # return redirect_to root_path
            return json_response(true, "Your prediction has been submitted. Lookout for email confirmation", { redirect_url: root_url, type: 4, prediction_id: @prediction.id })
          end
        end
      else
        # flash[:alert] = 'Please first pay to create prediction.'
        # return redirect_back fallback_location: root_path
        return json_response(false, "Please first pay to create prediction.", { redirect_back: root_path, type: 2 })
      end
    end
  end

  def complete_paypal_checkout
    begin
      ActiveRecord::Base.transaction do
        if paypal_order_id.present?
          payment_request = PaymentRequest.find_by(order_id: paypal_order_id)
          if payment_request.is_used == false
            match = payment_request.pay_req_able # here pay_req_able is Match model.
            if match.present?
              request_details = payment_request.details.with_indifferent_access
              prediction = match.predictions.new(request_details[:prediction_detail])
              if prediction.save!
                payment_request.is_used = true
                payment_request.save!
                prediction.create_payment!(payment_status: 1, payment_request_id: payment_request.id)
                prediction.user.update(predictor_id: match.id)
                puts "info: success => prediction create successfully."
              else
                puts "info: error => failed to store prediction."
                raise "Invalid prediction params."
              end
              capture_response = Payment::PaypalCapture.new.capture_order(paypal_order_id)
              if capture_response.present?
                begin
                  ApplicationMailer.user_prediction(match, prediction, request.base_url).deliver_later
                rescue
                  puts "Oops, failed to send email."
                end
                # flash[:success] = "Prediction saved successfully."
                return json_response(true, "Prediction saved successfully.", { redirect_url: root_url, type: 4, prediction_id: prediction.id })
              else
                raise "Oops, failed to capture order."
              end
            else
              raise "invalid match_id."
            end
          else
            raise "Oops, invalid Order ID."
          end
        else
          raise "Oops, invalid Order ID."
        end
      end
    rescue => e
      return json_response(false, (e&.message || "Oops, something went wrong."), { type: 2 })
    end
  end

  def bank_details; end

  def full_game_detail; end

  def update_prediction
    begin
      prediction = Prediction.find(params[:prediction_id])

      if DateTime.current > prediction.match.start_time
        return json_response(false, "Sorry, match started.", { type: 2, prediction_id: prediction.id })
      end

      if prediction.match.payment_required_for_prediction? && (prediction.payment.payment_status_unpaid? || prediction.payment_status.blank?)
        return json_response(false, "Please first pay to create prediction.", { type: 2, prediction_id: prediction.id })
      end
    rescue
      return json_response(false, "Oops, Something went wrong.", { type: 2 })
    end

    new_params = prediction.match.game.sport.sport_type == 3 ? { player_one_id: params[:player_one], player_two_id: params[:player_two] } : { home_score: params[:home_score], away_score: params[:away_score] }
    prediction.assign_attributes(new_params)
    if prediction.save
      json_response(true, "Your prediction has been submitted. Lookout for email confirmation", { redirect_url: root_url, type: 4, prediction_id: prediction.id })
    else
      json_response(false, "Oops, Something went wrong.", { type: 2, prediction_id: prediction.id })
    end
  end

  def prediction_info
    if params[:email].blank? || params[:match_id].blank?
      return json_response(false, "Oops, invalid params.", { type: 2 })
    end

    match = Match.find(params[:match_id])

    if DateTime.current > match.start_time
      return json_response(false, "Sorry, match started.", { type: 2 })
    end
    if match.predictors.where('lower(email) = ?', params[:email].downcase).present?
      return json_response(false, "Sorry, you have already predicted on this match.", { type: 3, prediction_id: match.predictions.where(user_id: match.predictors.where('lower(email) = ?', params[:email].downcase).first).first.id })
    end

    json_response(true, "Yes, you can make prediction.")
  end

  def player_image
    if params[:player_one]
      @player = Player.find(params[:player_one])
      @player_one = true
    else
      @player = Player.find(params[:player_two])
      @player_two = true
    end
    player_id = @player.player_id
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    tournament_players = "#{base_url}/golf/profile?id=#{player_id}"
    players_response = HTTParty.get(tournament_players)
    begin
      if players_response.code == 200
        players_response_body = Hash.from_xml(players_response.body)
        if players_response_body.present?
          response_body =  players_response_body.with_indifferent_access
          player_image = response_body['profile']['player']['image']
          if player_image.present?
            @response =  player_image
          end
        end
      end
    rescue => e
    end
  end

  def click_count
    @advertise.increment!(:click_count)
  end

  def scores
    redirect_to match_predictions_path(@match.link_code) unless @match.game&.sport&.sport_type == 3
  end

  private

  def find_match
    @match = Match.find_by(link_code: params[:match_id])
  end

  def find_advertise
   @advertise =  Advertise.find(params[:id])
  end

  def prediction_params
    params.require(:prediction).permit(:home_score, :away_score, :player_one_id, :player_two_id, :predicted_number, user_attributes: [:id, :name, :surname, :email, :password])
  end

  def yoco_request_token
    params.permit(:yoco_request_id)[:yoco_request_id]
  end

  def paypal_request?
    params[:paypal_request] == "true"
  end

  def paypal_order_id
    return nil if params[:order_id].blank?

    params[:order_id]
  end

  def check_advertise_plan
    return if @match.game.advertise.nil?
    if @match.predictions.count >= @match.game.advertise.plan.no_of_users
      flash[:alert] = 'sorry your prediction not saved due to plan exceeded'
      redirect_to match_predictions_path(@match.id)
    end
  end

  def check_predictors
    predictor_email = params[:prediction][:user_attributes][:email]
    predictor = @match.predictors.where(email: predictor_email).first
    prediction = @match.predictions.where(user_id: predictor.id).first if predictor.present?
    home_score = params[:prediction][:home_score]
      away_score = params[:prediction][:away_score]
   if predictor.present? && !params[:update_prediction].present?
      flash[:alert] = 'sorry you have already predicted on this match'
      redirect_to match_predictions_path(@match.link_code)
    end
  end
end
