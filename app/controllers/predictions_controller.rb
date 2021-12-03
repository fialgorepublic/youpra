class PredictionsController < ApplicationController
  before_action :find_match, only: %i[ index create bank_details full_game_detail ]
  before_action :check_advertise_plan, only: %i[ create ]
  before_action :check_predictors, only: %i[ create ]


  def index
    @prediction = @match.predictions.new
    @prediction.build_user
    @predictions = @match.predictions.where(payment_status: true).order(:ranking)
  end

  def new
    unless @match.match_status.nil?
      flash[:info] = 'The game has started. You can not predict anymore.'
      redirect_to match_predictions_path
    end
    @prediction = @match.predictions.new
    @prediction.build_user
  end

  def create
    base_url = request.base_url
    @prediction = @match.predictions.new(prediction_params)
    @prediction.predicted(params[:prediction][:home_score].to_i, params[:prediction][:away_score].to_i)
    if yoco_request_token.present?
      ActiveRecord::Base.transaction do
        if @prediction.save
          if @match.game.playing_purpose == "Each Player Put in" && @match.game.pay_option == "Players must pay online before they make prediction"
            if @match.game&.amount.present?
              total_charge = @match.game.amount
              if total_charge
                response = Payment::Yoco.charge_request(yoco_request_token, total_charge)
                if response
                  response_code = response.code
                  if response_code == "201"
                    response_body = JSON.parse(response.body, symbolize_names: true)
                    payment = @prediction.build_payment
                    payment.yoco_request_id = yoco_request_token
                    payment.yoco_response_id = response_body[:id]
                    payment.yoco_detail = response_body
                    if payment.save
                      puts "+++++++++++++++++++Done+++++++++++++++++++"
                      flash[:success] = 'Your prediction has been submitted. Lookout for email confirmation'
                      ApplicationMailer.user_prediction(@match, @prediction, base_url).deliver_later
                      return redirect_to root_path
                    else
                      return json_response(false, "Oops failed to save payment.", payment.errors)
                    end
                  else
                    return json_response(false, "Oops something went wrong on YOCO.", response.body)
                  end
                else
                  return json_response(false, "Oops something went wrong on YOCO.")
                end
              else
                return json_response(false, "Invalid charge amount.")
              end
            else
              return json_response(false, "Oops, invalid charge.")
            end
          end
        else
          raise ActiveRecord::Rollback
          # return json_response(false, "Oops, something went wrong.")
        end
      end
    elsif paypal_request?
      if @match.game.sport.sport_type == 3
        return json_response(false, "Please select player one.") if prediction_params[:player_one_id].blank?
        return json_response(false, "Please select player two.") if prediction_params[:player_two_id].blank?
        return json_response(false, "Please select different players.") if prediction_params[:player_one_id] == prediction_params[:player_two_id]
      elsif [1, 2].include?(@match.game.sport.sport_type)
        return json_response(false, "Please fill home team score input.") if prediction_params[:home_score].blank?
        return json_response(false, "Please fill away team score input.") if prediction_params[:away_score].blank?
      end
      return json_response(false, "Please fill user name input.") if prediction_params[:user_attributes][:name].blank?
      return json_response(false, "Please fill user email input.") if prediction_params[:user_attributes][:email].blank?

      if @prediction&.user&.email.present? && User.where(id: @match.predictions.pluck(:user_id), email: @prediction.user.email).count == 0
        # if PaypalCheckoutRequest.where('predictor_email ILIKE :email AND match_id = :match_id', email: @prediction.user.email.downcase, match_id: @match.id).count == 0
          if @prediction.valid?
            if @match.game.playing_purpose == "Each Player Put in" && @match.game.pay_option == "Players must pay online before they make prediction"
              if @match.game&.amount.present?
                total_charge = @match.game.amount
                if total_charge
                  if @match&.game&.currency&.name != "ZAR"
                    co_response = Payment::PaypalCheckout.new.create_order(total_charge, @match&.game&.currency&.name, true)
                    if co_response.present?
                      puts "info: success prediction => #{@prediction.inspect}"
                      puts "info: success co_response => #{co_response.inspect}"
                      if co_response.status_code == 201
                        data = {}
                        data[:match_id] = @match.id
                        data[:order_id] = co_response.result&.id
                        data[:predictor_email] = @prediction&.user&.email
                        data[:prediction_detail] = prediction_params.as_json
                        data[:checkout_request_detail] = co_response.as_json
                        data[:is_used] = false
                        checkout_request = PaypalCheckoutRequest.new(data)
                        if checkout_request.save
                          puts "info: success => checkout_request created #{checkout_request}."
                          return json_response(true, "Successful", { paypal_response: co_response })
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
                    puts "info: error => match currency is ZAR."
                    return json_response(false, "ZAR is not allowed in Paypal.")
                  end
                else
                  puts "info: error => Invalid charge amount."
                  return json_response(false, "Oops, invalid charge amount.")
                end
              else
                puts "info: error => Oops, invalid charge."
                return json_response(false, "Oops, invalid charge.")
              end
            else
              return json_response(false, "Payment is not required here.")
            end
          else
            puts "info: error => prediction object is not valid #{prediction_params}."
            return json_response(false, "Oops, invalid fields.")
          end
        # else
        #   puts "info: error => prediction checkout order already added by this user."
        #   return json_response(false, "Oops, checkout already added by this email.")
        # end
      else
        puts "info: error => prediction already added by this user."
        return json_response(false, "Oops, prediction already created by this email.")
      end
    else
      if @prediction.save
        @prediction.user.update(predictor_id: @match.id)
        if @match.game.pay_option == "Provide your banking details below"
          @prediction.update(payment_status: false)
          flash[:success] = 'Pay in organizer account to view your prediction on leaderboard'
          redirect_to bank_details_match_predictions_path(@match.link_code)
          ApplicationMailer.leaderboard_link(@match, @prediction, base_url).deliver_later
        else
          flash[:success] = 'Your prediction has been submitted. Lookout for email confirmation'
          ApplicationMailer.user_prediction(@match, @prediction, base_url).deliver_later
          redirect_to root_path
        end
      end
    end
  end

  def complete_paypal_checkout
    if paypal_order_id.present?
      checkout_request = PaypalCheckoutRequest.find_by(order_id: paypal_order_id)
      if checkout_request.is_used == false
        match = Match.find(checkout_request.match_id)
        if match.present?
          prediction = match.predictions.new(checkout_request.prediction_detail)
          if prediction.save
            checkout_request.is_used = true
            checkout_request.save
            prediction.create_payment(paypal_checkout_request_id: checkout_request.id)
            puts "info: success => prediction create successfully."
          else
            puts "info: error => failed to create prediction #{prediction.errors}."
          end
        else
          puts "info: error => invalid match_id."
          return nil
        end
      else
        puts "info: error => invalid order_id."
        return nil
      end
    end
  end

  def bank_details; end

  def full_game_detail; end

  def update_prediction
    prediction = Prediction.find(params[:prediction])
    if prediction.update(home_score: params[:home_score], away_score: params[:away_score])
      flash[:success] = 'Prediction Updated successfully'
      redirect_to match_predictions_path
    end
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

  private

  def find_match
    @match = Match.find_by(link_code: params[:match_id])
  end

  def prediction_params
    params.require(:prediction).permit(:home_score, :away_score, :player_one_id, :player_two_id, user_attributes: [:id, :name, :surname, :email, :password])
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
