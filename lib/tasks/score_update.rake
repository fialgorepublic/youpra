namespace :score_update do
  desc "update score of all sports"

  task all: :environment do
    sports = Sport.where.not(short_name: nil).distinct(:short_name)
    sports.each do |sport|
      begin
        puts "+++++++++++++++++++++++++++++++++++"
        puts "debug: sport #{sport.short_name}.\n"
        url = "http://www.goalserve.com/getfeed/eb78e45cd42f493af6b608d97118738d/#{sport_path_wrapper(sport.short_name)}"
        response = HTTParty.get(url)
        if response.code == 200
          body = Hash.from_xml(response.body).with_indifferent_access
          if body.dig(:scores, :category).is_a? Array
            body.dig(:scores, :category).each do |category|
              category_handler(category)
            end
          elsif body.dig(:scores, :category).is_a? Hash
            category_handler(body.dig(:scores, :category))
          end
        end
      rescue => e
        puts "debug: error => #{sport.short_name}"
        puts "debug: error => #{e}"
        next
      end
    end
  end

  def sport_path_wrapper(sport)
    case sport
    when "soccernew"
      return "soccernew/live"
    when "cricket"
      return "cricket/livescore"
    when "golf"
      return "#{sport}/live"
    when "rugbyleague"
      return "rugbyleague/home"
    else
      return "#{sport}/home"
    end
  end

  def match_update_attributes(type, data)
    match_hash = {}
    case type
    when 1, 2
      match_hash[:home_team] = data.dig(:localteam, :totalscore).to_i if data.dig(:localteam, :totalscore).present?
      if data.dig(:visitorteam, :totalscore).present?
      match_hash[:away_team] = data.dig(:visitorteam, :totalscore).to_i
      else
        match_hash[:away_team] = data.dig(:awayteam, :totalscore).to_i
      end
      if type == 2
        if data.dig(:matchinfo, :info).is_a? Array
          toss = data.dig(:matchinfo, :info).select { |info| info[:name] == "Toss" }.first
          if toss.present?
            localteam_name = data.dig(:localteam, :name)
            visitorteam_name = data.dig(:visitorteam, :name)
            if toss[:value].include?(localteam_name)
              if toss[:value].include?("elected to bat first")
                match_hash[:bat_first] = 1
              elsif toss[:value].include?("elected to bowl first")
                match_hash[:bat_first] = 2
              end
            elsif toss[:value].include?(visitorteam_name)
              if toss[:value].include?("elected to bat first")
                match_hash[:bat_first] = 2
              elsif toss[:value].include?("elected to bowl first")
                match_hash[:bat_first] = 1
              end
            end
          end
        end
      end
    when 3
    else
      # type code here
    end
    match_hash
  end

  def category_handler(category)
    if category[:match].is_a? Array
      category[:match].each do |match|
        puts "debug: match_id #{match[:id]}."
        if match[:id].present?
          match_handler(match)
        end
      end
    elsif category[:match].is_a? Hash
      puts "debug: match_id #{category.dig(:match, :id)}."
      if category.dig(:match, :id).present?
        match_handler(category.dig(:match))
      end
    else
      puts "debug: score_update:basket not[:array, :hash]"
    end
  end

  def match_handler(match)
    match_results = MatchResult.joins(match: { game: [:preload_game] }).where(preload_games: { match_id: match[:id] })
    match_results.each do |match_result|
      sport_type = match_result.match&.game&.preload_game&.sport&.sport_type
      if sport_type.present?
        puts "debug: match_result updated #{match_result.id}"
        match_result.update(match_update_attributes(sport_type, match))
        youpra_match = match_result.match
        if youpra_match.predictions.any?
          @predictions = youpra_match.predictions.where(payment_status: true).order(:ranking)
          @data = Ranking.get_predictions_hash(@predictions, youpra_match)
          @calculate = Ranking.calculate_prediction(youpra_match.game.sport.sport_type, @data) if (@data[:result][:score][:home_team] > 0 || @data[:result][:score][:away_team] > 0)
        end
        if youpra_match.present?
          y_match_params = {}
          status = match[:status]
          if status == "Not Started"
            y_match_params[:match_status] = nil
          elsif status == "Finished"
            y_match_params[:match_status] = '2'
            ApplicationMailer.winner_email(youpra_match).deliver_later if youpra_match.predictions.any? && !youpra_match.winner_informed?
          else
            y_match_params[:match_status] = '1'
            if youpra_match.start_time.present? && youpra_match.start_time <= DateTime.now
              y_match_params[:match_time] = ((DateTime.now - youpra_match.start_time.to_datetime) * 24 * 60).ceil
            end
          end
          puts "debug: match updated #{youpra_match.id}"
          youpra_match.update(y_match_params)
        end
      end
    end
  end
end
