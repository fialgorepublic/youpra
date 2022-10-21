class Ranking

  def self.get_predictions_hash(predictions, match)
    if match.game&.sport&.sport_type == 3
      score = {}
      predictions = {}
      match.match_result.type_three_details.each do |type_three_detail|
        score["player_id_#{type_three_detail.player.id}"] = {
          home_team: type_three_detail.player.name,
          actual_points_awarded: type_three_detail.actual_points_awarded || 0
        }
      end
      match.predictions.each do |prediction|
        predictions[:"prediction_id_#{prediction.id}"] = {
          player: prediction.user.name,
          option_1: {
            player_id: prediction.player_one.id,
            name: prediction.player_one.name
          },
          option_2: {
            player_id: prediction.player_two.id,
            name: prediction.player_two.name
          }
        }
      end
      return {
        result: {
          score: score
        },
        predictions: predictions
      }
    elsif match.game&.sport&.sport_type == 4
      prediction_hash = {}
      predictions.each do |prediction|
        prediction_hash[:"#{prediction.id}"] = {
          player: prediction.user.name,
          predicted_number: prediction.predicted_number,
          difference: (match.match_result.actual_number - prediction.predicted_number).abs
        }
      end
      return {
        result: {
          actual_result: match.match_result.actual_number
        },
        predictions: prediction_hash.sort_by{|k,v| v[:difference].to_i}.to_h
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
      home_team_score = match.match_result&.home_team.present? ? match.match_result&.home_team : 0
      away_team_score = match.match_result&.away_team.present? ? match.match_result&.away_team : 0 
      return {
        result: {
          score: {
            home_team: home_team_score,
            away_team: away_team_score
          },
          actual_result: MatchResult.actual_results[match.match_result.actual_result],
          bat_first: MatchResult.bat_firsts[match.match_result.bat_first]
        },
        predictions: prediction_hash
      }
    end
  end

  def self.calculate_prediction(type, data)
    mod_ranks = {}
    case type
    when 1
      min_combined_difference = nil
      data[:predictions].each do |key, value|
        mod_ranks[:combined_difference_total] = 0 if mod_ranks[:combined_difference_total].nil?
        mod_ranks[:combined_result_point] = 0 if mod_ranks[:combined_result_point].nil?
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
          mod_ranks[:combined_result_point] = mod_ranks[:combined_result_point] + 1
        else
          mod_ranks[:predictions][key][:result_point] = 0
        end
      end
      data[:predictions].each do |key, value|
        mod_ranks[:predictions][key][:unique_player_points] = (1 - (mod_ranks[:predictions][key][:combined_difference].to_f / mod_ranks[:combined_difference_total].to_f)).abs
        # if (data[:result][:actual_result] == 2 && min_combined_difference == mod_ranks[:predictions][key][:combined_difference]) || (mod_ranks[:predictions][key][:result_point] == 1 && min_combined_difference == mod_ranks[:predictions][key][:combined_difference])
        #   mod_ranks[:predictions][key][:closest_point] = 1
        # else
        #   mod_ranks[:predictions][key][:closest_point] = 0
        # end
        if mod_ranks[:combined_result_point] > 0
          if mod_ranks[:predictions][key][:result_point] == 0
            mod_ranks[:predictions][key][:closest_point] = 0
          else
            if min_combined_difference == mod_ranks[:predictions][key][:combined_difference]
              mod_ranks[:predictions][key][:closest_point] = 1
            else
              mod_ranks[:predictions][key][:closest_point] = 0
            end
          end
        else
          if min_combined_difference == mod_ranks[:predictions][key][:combined_difference]
            mod_ranks[:predictions][key][:closest_point] = 1
          else
            mod_ranks[:predictions][key][:closest_point] = 0
          end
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
          prediction = Prediction.find(key.to_s.split("_")[1].to_i)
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
        if mod_ranks[:predictions][key][:result_point] == 1 && min_score_and_margin_difference == mod_ranks[:predictions][key][:score_and_margin_difference]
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
        next if data.dig(:result, :score, "player_id_#{value[:option_1][:player_id]}").blank?
        next if data.dig(:result, :score, "player_id_#{value[:option_2][:player_id]}").blank?
        mod_ranks[:predictions][key][:option_point_1] = data[:result][:score]["player_id_#{value[:option_1][:player_id]}"][:actual_points_awarded]
        mod_ranks[:predictions][key][:option_point_2] = data[:result][:score]["player_id_#{value[:option_2][:player_id]}"][:actual_points_awarded]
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
          prediction = Prediction.find(key.to_s.split("_")[2].to_i)
          prediction.update(ranking: value[:rank], points: is_numeric?(value[:total_points]) ? value[:total_points] : 0)
        end
        display_item[:player].sort!
        mod_ranks[:display] << display_item
      end
    when 4
      set_ranks = data[:predictions].map { |e, c, value| c[:difference] }.sort.uniq
      set_ranks.each_with_index do |rank, index|
        data[:predictions].each do |pre|
          if pre[1][:difference] == rank
            prediction = Prediction.find(pre[0].to_s)
            prediction.update(ranking: index + 1)
          end
        end
      end
      
    end
    mod_ranks
  end

  def self.inform_winner(score)
    return if score.match.match_status == 'match_start' || score.match.match_status.nil?
    match = score.match
    emails = []
    winners_hash = {}
    if match.game.prize.present?
      if match.game.prize.split_type == 'custom split'
        winners_count = match.game.prize.split_detail.keys.count
        winners = match.predictions.where(ranking: [1..winners_count]).order(:ranking)
        winners.each_with_index do |winner, index|
          winners_hash[winner.user.email] = match.game.prize.split_detail[(index+1).to_s]
        end
      elsif match.game.prize.split_type == 'equally split'
        winners_count = match.game.prize.split_detail.keys.count
        winners = match.predictions.where(ranking: [1..winners_count])
        winners.each_with_index do |winner, index|
          winners_hash[winner.user.email] = match.game.prize.split_detail[(index+1).to_s]
        end
      elsif match.game.prize.split_type == 'winner take all'
        
        winners = match.predictions.where(ranking: 1)
      winners.each do |winner|
        emails << winner.user.email
      end
      ApplicationMailer.winner_email(match, emails, match.game.amount.to_f).deliver_later if score.match.predictions.any? && !score.match.winner_informed?
      end
      winners_hash.each do |winner|
        @split_percent = winner[1]
        ApplicationMailer.winner_email(match, winner[0], @split_percent).deliver_later if score.match.predictions.any? && !score.match.winner_informed?
      end
    else
      winners = match.predictions.where(ranking: 1)
      winners.each do |winner|
        emails << winner.user.email
      end
      ApplicationMailer.winner_email(match, emails, '').deliver_later if score.match.predictions.any? && !score.match.winner_informed?
    end
  end

  def self.is_numeric?(obj)
    begin
      obj.to_s.match(/\A[+-]?\d+?(\.\d+)?\Z/) == nil ? false : true
    rescue
      false
    end
  end
end