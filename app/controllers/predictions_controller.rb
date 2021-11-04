class PredictionsController < ApplicationController
  before_action :find_match, only: %i[ index new create bank_details full_game_detail ]
  before_action :check_advertise_plan, only: %i[ create ]
  before_action :check_predictors, only: %i[ create ]

  def index
    if @match.predictions.present? && @match.match_result.present? && @match.match_end? && (@match.match_result.home_team.present? && @match.match_result.away_team.present?)
      @predictions = @match.predictions.where(payment_status: true).order(:ranking)
      @data = get_predictions_hash(@predictions, @match)
      @calculate = calculate_prediction(@match.game.sport.sport_type, @data)
    else
      @predictions = @match.predictions.where(payment_status: true)
    end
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
      # begin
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
                      return redirect_to new_match_prediction_path(@match.id)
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
      # rescue => e
      #   json_response(false, "Oops, control in rescue block.", e)
      # end
    else
      if @prediction.save
        @prediction.user.update(predictor_id: @match.id)
        if @match.game.pay_option == "Players must pay into organizers bank account & organizer pays winner"
          @prediction.update(payment_status: false)
          flash[:success] = 'Pay in organizer account to view your prediction on leaderboard'
          redirect_to bank_details_match_predictions_path(@match.id)
          ApplicationMailer.leaderboard_link(@match, @prediction, base_url).deliver_later
        else
          flash[:success] = 'Your prediction has been submitted. Lookout for email confirmation'
          ApplicationMailer.user_prediction(@match, @prediction, base_url).deliver_later
          redirect_to new_match_prediction_path(@match.id)
        end
      end
    end
  end

  def bank_details; end

  def full_game_detail; end

  private

  def find_match
    @match = Match.find(params[:match_id])
  end

  def prediction_params
    params.require(:prediction).permit(:home_score, :away_score, :player_one_id, :player_two_id, user_attributes: [:id, :name, :surname, :email, :password])
  end

  def yoco_request_token
    params.permit(:yoco_request_id)[:yoco_request_id]
  end

  def get_predictions_hash(predictions, match)
    if match.game&.sport&.sport_type == 3
      score = {}
      predictions = {}
      match.match_result.type_three_details.each do |type_three_detail|
        score["player_id_#{type_three_detail.player.id}"] = {
          home_team: type_three_detail.player.name,
          actual_points_awarded: type_three_detail.player.actual_points_awarded
        }
      end
      match.predictions.each do |prediction|
        predictions[:"prediction_id_#{prediction.id}"] = {
          player: prediction.user.name,
          option_1: {
            player_id: player_one.id,
            name: player_one.name
          },
          option_2: {
            player_id: player_two.id,
            name: player_two.name
          }
        }
      end
      return {
        result: {
          score: score
        },
        predictions: predictions
      }
    elsif [1, 2].include?(match.game&.sport&.sport_type)
      prediction_hash = {}
      predictions.each do |prediction|
        prediction_hash[:"id_#{prediction.id}"] = {
          player: prediction.user.name,
          home_team: prediction.home_score,
          away_team: prediction.away_score,
          predicted_result: Prediction.predicted_results[prediction.predicted_result]
        }
      end
      return {
        result: {
          score: {
            home_team: match.match_result&.home_team,
            away_team: match.match_result&.away_team
          },
          actual_result: MatchResult.actual_results[match.match_result.actual_result],
          bat_first: MatchResult.bat_firsts[match.match_result.bat_first]
        },
        predictions: prediction_hash
      }
    end
  end

  def calculate_prediction(type, data)
    mod_ranks = {}
    case type
    when 1
      min_combined_difference = nil
      data[:predictions].each do |key, value|
        mod_ranks[:combined_difference_total] = 0 if mod_ranks[:combined_difference_total].nil?
        mod_ranks[:predictions] = {} if mod_ranks[:predictions].blank?
        mod_ranks[:display] = []
        mod_ranks[:predictions][key] = {} if mod_ranks[:predictions][key].nil?
        mod_ranks[:predictions][key][:player] = value[:player]
        mod_ranks[:predictions][key][:home_difference] = (data[:result][:score][:home_team] - value[:home_team]).abs
        mod_ranks[:predictions][key][:away_difference] = (data[:result][:score][:away_team] - value[:away_team]).abs
        mod_ranks[:predictions][key][:combined_difference] = mod_ranks[:predictions][key][:home_difference] + mod_ranks[:predictions][key][:away_difference]
        if min_combined_difference != nil
          min_combined_difference = mod_ranks[:predictions][key][:combined_difference] if mod_ranks[:predictions][key][:combined_difference] < min_combined_difference
        else
          min_combined_difference = mod_ranks[:predictions][key][:combined_difference]
        end
        mod_ranks[:combined_difference_total] += mod_ranks[:predictions][key][:combined_difference]
        if value[:predicted_result] == data[:result][:actual_result]
          mod_ranks[:predictions][key][:result_point] = 1
        else
          mod_ranks[:predictions][key][:result_point] = 0
        end
      end
      data[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:unique_player_points] = (1 - (mod_ranks[:predictions][key][:combined_difference].to_f / mod_ranks[:combined_difference_total].to_f)).abs
        if min_combined_difference == mod_ranks[:predictions][key][:combined_difference]
          mod_ranks[:predictions][key][:closest_point] = 1
        else
          mod_ranks[:predictions][key][:closest_point] = 0
        end
        mod_ranks[:predictions][key][:total_points] = (mod_ranks[:predictions][key][:unique_player_points] + mod_ranks[:predictions][key][:result_point] + mod_ranks[:predictions][key][:closest_point])
      end
      ranks = []
      mod_ranks[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:rank] = mod_ranks[:predictions].count { |c_key, c_value| c_value[:total_points] > value[:total_points] } + 1
        ranks << mod_ranks[:predictions][key][:rank] unless ranks.include?(mod_ranks[:predictions][key][:rank])
      end
      i = 0
      ranks.sort.each do |rank|
        display_item = {}
        display_item[:pos] = "#{rank}"
        display_item[:player] = []
        mod_ranks[:predictions].each do |key, value|
          display_item[:player] << value[:player] if value[:rank] == rank
          prediction = Prediction.find(key.split("-")[1].to_i)
          prediction.update(ranking: value[:rank], points: value[:total_points])
          puts "=================================#{i += 1}"
        end
        display_item[:player].sort!
        mod_ranks[:display] << display_item
      end
    when 2
      min_score_and_margin_difference = nil
      data[:predictions].each do |key, value|
        mod_ranks[:combined_total_runs_difference] = 0 if mod_ranks[:combined_total_runs_difference].nil?
        mod_ranks[:predictions] = {} if mod_ranks[:predictions].nil?
        mod_ranks[:display] = []
        mod_ranks[:predictions][key] = {} if mod_ranks[:predictions][key].nil?
        mod_ranks[:predictions][key][:player] = value[:player]
        mod_ranks[:predictions][key][:total_runs_difference] = ((data[:result][:score][:home_team] + data[:result][:score][:away_team]) - (value[:home_team] + value[:away_team])).abs
        mod_ranks[:combined_total_runs_difference] += mod_ranks[:predictions][key][:total_runs_difference]
        if data[:result][:actual_result] == value[:predicted_result]
          if data[:result][:bat_first] == 1
            mod_ranks[:predictions][key][:score_difference] = (data[:result][:score][:home_team] - value[:home_team]).abs
          elsif data[:result][:bat_first] == 2
            mod_ranks[:predictions][key][:score_difference] = (data[:result][:score][:away_team] - value[:away_team]).abs
          else
            mod_ranks[:predictions][key][:score_difference] = nil
          end
          mod_ranks[:predictions][key][:margin_difference] = ((data[:result][:score][:home_team] - data[:result][:score][:away_team]).abs - (value[:home_team] - value[:away_team]).abs).abs
          mod_ranks[:predictions][key][:score_and_margin_difference] = mod_ranks[:predictions][key][:score_difference] + mod_ranks[:predictions][key][:margin_difference]
        else
          mod_ranks[:predictions][key][:score_difference] = nil
          mod_ranks[:predictions][key][:margin_difference] = nil
          mod_ranks[:predictions][key][:score_and_margin_difference] = nil
        end
        if min_score_and_margin_difference != nil
          min_score_and_margin_difference = mod_ranks[:predictions][key][:score_and_margin_difference] if mod_ranks[:predictions][key][:score_and_margin_difference] != nil && mod_ranks[:predictions][key][:score_and_margin_difference] < min_score_and_margin_difference
        else
          min_score_and_margin_difference = mod_ranks[:predictions][key][:score_and_margin_difference]
        end
        if value[:predicted_result] == data[:result][:actual_result]
          mod_ranks[:predictions][key][:result_point] = 1
        else
          mod_ranks[:predictions][key][:result_point] = 0
        end
      end
      data[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:unique_player_points] = (1 - (mod_ranks[:predictions][key][:total_runs_difference].to_f / mod_ranks[:combined_total_runs_difference].to_f)).abs
        if min_score_and_margin_difference == mod_ranks[:predictions][key][:score_and_margin_difference]
          mod_ranks[:predictions][key][:score_plus_margin_point] = 1
        else
          mod_ranks[:predictions][key][:score_plus_margin_point] = 0
        end
        mod_ranks[:predictions][key][:total_points] = (mod_ranks[:predictions][key][:unique_player_points] + mod_ranks[:predictions][key][:result_point] + mod_ranks[:predictions][key][:score_plus_margin_point])
      end
      ranks = []
      mod_ranks[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:rank] = mod_ranks[:predictions].count { |c_key, c_value| c_value[:total_points] > value[:total_points] } + 1
        ranks << mod_ranks[:predictions][key][:rank] unless ranks.include?(mod_ranks[:predictions][key][:rank])
      end
      ranks.sort.each do |rank|
        display_item = {}
        display_item[:pos] = "#{rank}"
        display_item[:player] = []
        mod_ranks[:predictions].each do |key, value|
          display_item[:player] << value[:player] if value[:rank] == rank
          prediction = Prediction.find(key.to_s.split("_")[1].to_i)
          prediction.update(ranking: value[:rank], points: value[:total_points])
        end
        display_item[:player].sort!
        mod_ranks[:display] << display_item
      end
    when 3
      min_option_point_1 = nil
      data[:predictions].each do |key, value|
        mod_ranks[:total_combined_option_points] = 0 if mod_ranks[:total_combined_option_points].nil?
        mod_ranks[:predictions] = {} if mod_ranks[:predictions].nil?
        mod_ranks[:display] = []
        mod_ranks[:predictions][key] = {} if mod_ranks[:predictions][key].nil?
        mod_ranks[:predictions][key][:player] = value[:player]
        mod_ranks[:predictions][key][:option_point_1] = data[:result][:score][:"player_id_#{value[:option_1][:player_id]}"][:actual_points_awarded]
        mod_ranks[:predictions][key][:option_point_2] = data[:result][:score][:"player_id_#{value[:option_2][:player_id]}"][:actual_points_awarded]
        mod_ranks[:predictions][key][:combined_option_points] = mod_ranks[:predictions][key][:option_point_1] + mod_ranks[:predictions][key][:option_point_2]
        mod_ranks[:total_combined_option_points] += mod_ranks[:predictions][key][:combined_option_points]
        if min_option_point_1 != nil
          min_option_point_1 = mod_ranks[:predictions][key][:option_point_1] if mod_ranks[:predictions][key][:option_point_1] < min_option_point_1
        else
          min_option_point_1 = mod_ranks[:predictions][key][:option_point_1]
        end

      end
      data[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:unique_player_points] = (1 - (mod_ranks[:predictions][key][:combined_option_points].to_f / mod_ranks[:total_combined_option_points].to_f)).abs
        if min_option_point_1 == mod_ranks[:predictions][key][:option_point_1]
          mod_ranks[:predictions][key][:first_pick_bonus] = 1
        else
          mod_ranks[:predictions][key][:first_pick_bonus] = 0
        end
        mod_ranks[:predictions][key][:total_points] = mod_ranks[:predictions][key][:unique_player_points] + mod_ranks[:predictions][key][:first_pick_bonus]
      end
      ranks = []
      mod_ranks[:predictions].each do |key, value|
        p mod_ranks[:predictions][key][:rank] = mod_ranks[:predictions].count { |c_key, c_value| c_value[:total_points] > value[:total_points] } + 1
        ranks << mod_ranks[:predictions][key][:rank] unless ranks.include?(mod_ranks[:predictions][key][:rank])
      end
      ranks.sort.each do |rank|
        display_item = {}
        display_item[:pos] = "#{rank}"
        display_item[:player] = []
        mod_ranks[:predictions].each do |key, value|
          display_item[:player] << value[:player] if value[:rank] == rank
        end
        display_item[:player].sort!
        mod_ranks[:display] << display_item
      end
    end
    mod_ranks
  end

  def check_advertise_plan
    return if @match.game.advertise.nil?
    if @match.predictions.count >= @match.game.advertise.plan.no_of_users
      flash[:alert] = 'sorry your prediction not saved due to plan exceeded'
      redirect_to new_match_prediction_path(@match.id)
    end
  end

  def check_predictors
    predictor_email = params[:prediction][:user_attributes][:email]
    find_predictor = @match.predictors.where(email: predictor_email)
    if find_predictor.any?
      flash[:alert] = 'sorry you have already predicted on this match'
      redirect_to new_match_prediction_path(@match.id)
    end
  end
end
