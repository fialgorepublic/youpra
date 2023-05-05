require 'algo_deep_search'

namespace :score_update_v2 do
  desc "update score of all sports"

  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    white_listed_sports = %w[soccernew baseball rugbyleague rugby hockey bsktbl tennis_scores cricket football golf f1-schedule motogp-schedule]
    # white_listed_sports = %w[soccernew baseball rugbyleague rugby hockey bsktbl tennis_scores cricket football golf motogp-schedule]
    sports_list = Sport.where(short_name: white_listed_sports)
    sports_list.each do |sports|
      begin
        su_v2_sport_path_wrapper(sports.short_name).each do |path|
          live_score_url = "#{base_url}/#{path}"
          puts "debug: info #{sports.name} => live_score_url: #{live_score_url}"
          response = HTTParty.get(live_score_url)
          if response.code == 200
            body = Hash.from_xml(response.body).with_indifferent_access
            if sports.sport_type == 3
              body.find_all_values_for(:tournament).flatten.each do |gs_match|
                su_v2_match_handler(gs_match, sports)
              end
            else
              body.find_all_values_for(:match).flatten.each do |gs_match|
                su_v2_match_handler(gs_match, sports)
              end
            end
          end
        end
      rescue => e
        puts "debug: error #{sports.name} => score_update_v2 rescue #{e&.inspect}"
        next
      end
    end
  end

  def su_v2_sport_path_wrapper(sport)
    case sport
      when "cricket"
        %W[#{sport}/livescore]
      # when "football"
      #   %W[#{sport}/nfl-scores #{sport}/fbs-scores]
    when "golf"
      %W[#{sport}/live]
    when "motogp-schedule"
      %W[motors/#{sport}/live]
    when "f1-schedule"
      %W[f1/live]
    else
      %W[#{sport}/home]
    end
  end

  def su_v2_winner_email(match_result)
    begin
      Ranking.inform_winner(match_result)
    rescue
      puts "debug: error su_v2_winner_email"
    end
  end

  def su_v2_match_handler(gs_match, sports)
    if sports.short_name == "soccernew"
      match_results = MatchResult.joins(match: { game: [:preload_game] }).where(preload_games: { match_id: gs_match[:fix_id] }).where("matches.start_date > ? ", (Time.zone.now - 2.months)).where("match_status != '2'")
    else
      match_results = MatchResult.joins(match: { game: [:preload_game] }).where(preload_games: { match_id: gs_match[:id] })..where("matches.start_date > ? ", (Time.zone.now - 2.months)).where("match_status != '2'")
    end
    match_results.each do |match_result|
      begin
        match_data = {}
        result_data = {}
        case sports.short_name

          # -------------------------- soccernew --------------------------
        when "soccernew"
          if gs_match[:status].include?(":") # match not started
            match_data[:match_status] = nil
          else
            if %w[AET FT].include?(gs_match[:status])
              match_data[:match_status] = "2" # match ended
              match_data[:match_time] == nil
              su_v2_winner_email(match_result)
            else
              match_data[:match_status] = "1" # match started
              if gs_match[:status]&.match(/^(\d)+$/)
                match_data[:match_time] == gs_match[:status].to_i
              end
            end
            result_data[:home_team] = gs_match.dig(:localteam, :goals)&.to_i
            result_data[:away_team] = gs_match.dig(:visitorteam, :goals)&.to_i
          end
          match_data[:match_time_status] = gs_match.dig(:status) || ""
          match_data[:match_timer] = gs_match.dig(:timer) || ""

          # -------------------------- mix --------------------------
        when "baseball", "rugbyleague", "rugby", "hockey", "bsktbl"
          if gs_match[:status] == "Not Started"
            match_data[:match_status] = nil
          elsif gs_match[:status] == "Finished"
            match_data[:match_status] = "2" # match ended
            match_data[:match_time] == nil
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = "1" # match started
            if gs_match[:status]&.match(/^(\d)+$/)
              match_data[:match_time] == gs_match[:status].to_i
            end
          end
          match_data[:match_time_status] = gs_match.dig(:status) || ""
          match_data[:match_timer] = gs_match.dig(:timer) || ""
          result_data[:home_team] = gs_match.dig(:localteam, :totalscore)&.to_i
          result_data[:away_team] = gs_match.dig(:awayteam, :totalscore)&.to_i
          # -------------------------- football --------------------------
        when "football"
          if gs_match[:status] == "Not Started"
            match_data[:match_status] = nil
          elsif gs_match[:status] == "Finished"
            match_data[:match_status] = "2" # match ended
            match_data[:match_time] == nil
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = "1" # match started
            if gs_match[:status]&.match(/^(\d)+$/)
              match_data[:match_time] == gs_match[:status].to_i
            end
          end
          match_data[:match_time_status] = gs_match.dig(:status) || ""
          match_data[:match_timer] = gs_match.dig(:timer) || ""
          result_data[:home_team] = gs_match.dig(:hometeam, :totalscore)&.to_i
          result_data[:away_team] = gs_match.dig(:awayteam, :totalscore)&.to_i

          # -------------------------- tennis_scores --------------------------
        when "tennis_scores"
          if gs_match[:status] == "Not Started"
            match_data[:match_status] = nil
          elsif gs_match[:status] == "Finished"
            match_data[:match_status] = "2" # match ended
            match_data[:match_time] == nil
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = "1" # match started
            if gs_match[:status]&.match(/^(\d)+$/)
              match_data[:match_time] == gs_match[:status].to_i
            end
          end
          match_data[:match_time_status] = gs_match.dig(:status) || ""
          match_data[:match_timer] = gs_match.dig(:timer) || ""
          result_data[:home_team] = gs_match.dig(:player)[0]&.dig(:totalscore)&.to_i
          result_data[:away_team] = gs_match.dig(:player)[1]&.dig(:totalscore)&.to_i
          # -------------------------- golf --------------------------
        when "golf"
          if gs_match[:status] == 'Not Started'
            match_data[:match_status] = nil
          elsif gs_match[:status] == 'Finished' || gs_match[:status] == 'Final'
            match_data[:match_status] = '2' # match_end
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = '1' # match_start
          end

          gs_match['player'].each do |player|
            get_player = match_result.match.players.find_by(player_id: player['id'])
            # if get_player.present?
            #   if match_result.type_three_details.any? && match_result.type_three_details.count == gs_match['player'].count
            #     match_result.type_three_details.where(player_id: get_player.id).update(actual_points_awarded: player['pos'], total: player['scoreToPar'])
            #   else
            #     match_result.type_three_details.create!(player_id: get_player.id, actual_points_awarded: player['pos'], total: player['scoreToPar'])
            #   end
            # end
            if get_player.present?
              detail = match_result.type_three_details.find_or_initialize_by(player_id: get_player.id)
              detail.actual_points_awarded = player['pos']
              detail.total = player['scoreToPar']
              detail.save
            end
          end
          # -------------------------- motogp-schedule --------------------------
        when "motogp-schedule"
          race = gs_match['race']
          if race[:status] == 'Not Started'
            match_data[:match_status] = nil
          elsif race[:status] == 'Finished'
            match_data[:match_status] = '2' # match_end
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = '1' # match_start
          end

          drivers = race['results']['driver']
          drivers.each do |player|
            get_player = match_result.match.players.find_by(player_id: player['driver_id'])
            if get_player.present?
              detail = match_result.type_three_details.find_or_initialize_by(player_id: get_player.id)
              detail.actual_points_awarded = player['pos']
              detail.save
            end
          end
          # -------------------------- formula-one --------------------------
        when "f1-schedule"
          race = gs_match['race']
          if race[:status] == 'Not Started'
            match_data[:match_status] = nil
          elsif race[:status] == 'Finished'
            match_data[:match_status] = '2' # match_end
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = '1' # match_start
          end

          drivers = race['results']['driver']
          drivers.each do |player|
            get_player = match_result.match.players.find_by(player_id: player['driver_id'])
            if get_player.present?
              detail = match_result.type_three_details.find_or_initialize_by(player_id: get_player.id)
              detail.actual_points_awarded = player['pos']
              detail.total = player['time']
              detail.save
            end
          end
          # -------------------------- cricket --------------------------
        when "cricket"
          if gs_match[:status] == "Not Started"
            match_data[:match_status] = nil
          elsif gs_match[:status] == "Finished"
            match_data[:match_status] = "2" # match ended
            match_data[:match_time] == nil
            su_v2_winner_email(match_result)
          else
            match_data[:match_status] = "1" # match started
            if gs_match[:status]&.match(/^(\d)+$/)
              match_data[:match_time] == gs_match[:status].to_i
            end
          end

          gs_localteam = gs_match.dig(:localteam).dup
          gs_visitorteam = gs_match.dig(:visitorteam).dup

          if gs_match.dig(:localteam, :name) != match_result.match.home_team.title && gs_match.dig(:visitorteam, :name) != match_result.match.away_team.title
            gs_localteam = gs_match.dig(:visitorteam).dup
            gs_visitorteam = gs_match.dig(:localteam).dup
          end

          toss = gs_match.dig(:matchinfo, :info)&.select { |info| info[:name] == "Toss" }.first
          if toss.present?
            if toss[:value].include?(gs_localteam.dig(:name))
              if toss[:value].include?("elected to bat first")
                result_data[:bat_first] = 1
              elsif toss[:value].include?("elected to bowl first")
                result_data[:bat_first] = 2
              end
            elsif toss[:value].include?(gs_visitorteam.dig(:name))
              if toss[:value].include?("elected to bat first")
                result_data[:bat_first] = 2
              elsif toss[:value].include?("elected to bowl first")
                result_data[:bat_first] = 1
              end
            end
          end
          match_data[:match_time_status] = gs_match.dig(:status) || ""
          match_data[:match_timer] = gs_match.dig(:timer) || ""
          result_data[:home_team] = gs_localteam.dig(:totalscore)&.to_i
          result_data[:away_team] = gs_visitorteam.dig(:totalscore)&.to_i
        else
          puts "debug: error #{sports.name} => su_v2_match_handler don't know how to handle #{sports.short_name}"
          next
        end
        match_result.update(result_data)
        match_result.match.update(match_data)
        if match_result.match.predictions.any?
          @predictions = match_result.match.predictions.where(payment_status: true).order(:ranking)
          @data = Ranking.get_predictions_hash(@predictions, match_result.match)
          if match_result.match.game.sport.sport_type == 3
            @calculate = Ranking.calculate_prediction(match_result.match.game.sport.sport_type, @data)
          else
            @calculate = Ranking.calculate_prediction(match_result.match.game.sport.sport_type, @data)
          end
        end
        puts "debug: info #{sports.name} => match: #{match_result.match.id} == #{gs_match[:id]} updated"
      rescue => e
        puts "debug: error #{sports.name} => su_v2_match_handler rescue #{e&.inspect}"
        next
      end
    end
  end
end
