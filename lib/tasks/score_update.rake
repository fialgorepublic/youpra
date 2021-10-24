namespace :score_update do
  desc "update score of all sports"
  task all: :environment do
    sports = Sport.where.not(short_name: nil).distinct(:short_name)
    sports.each do |sport|
      begin
        url = "http://www.goalserve.com/getfeed/eb78e45cd42f493af6b608d97118738d/#{sport_path_wrapper(sport.short_name)}"
        response = HTTParty.get(url)
        if response.code == 200
          body = Hash.from_xml(response.body).with_indifferent_access
          body[:scores][:category].each do |category|
            if category[:match].is_a? Array
              category[:match].each do |match|
                if match[:id].present?
                  match_results = MatchResult.joins(match: { game: [:preload_game] }).where(preload_games: { match_id: match[:id] })
                  match_results.each do |match_result|
                    sport_type = match_result.match&.game&.preload_game&.sport&.sport_type
                    if sport_type.present?
                      puts "debug: update #{match[:id]}"
                      match_result.update(match_update_attributes(sport_type, match))
                    end
                  end
                end
              end
            elsif category[:match].is_a? Hash
              if category[:match][:id].present?
                match_results = MatchResult.joins(match: { game: [:preload_game] }).where(preload_games: { match_id: category[:match][:id] })
                match_results.each do |match_result|
                  sport_type = match_result.match&.game&.preload_game&.sport&.sport_type
                  if sport_type.present?
                    puts "debug: update #{category[:match][:id]}"
                    match_result.update(match_update_attributes(sport_type, category[:match]))
                  end
                end
              end
            end
          end
        end
      rescue => e
        puts "debug: #{sport.short_name}"
        puts "debug: #{e}"
        next
      end
    end
  end

  def sport_path_wrapper(sport)
    case sport
    when "basket"
      return "bsktbl/home"
    when "cricket"
      return "cricket/livescore"
    when "darts"
      return "#{sport}/home"
    when "hockey"
      return "hockey/home"
    when "rugbyleague"
      return "rugby/home"
    when "football"
      return "football/home"
    else
      return "#{sport}/home"
    end
  end

  def match_update_attributes(type, data)
    match_hash = {}
    case type
    when 1, 2
      match_hash[:home_team] = data.dig(:localteam, :totalscore).to_i if data.dig(:localteam, :totalscore).present?
      match_hash[:away_team] = data.dig(:visitorteam, :totalscore).to_i if data.dig(:localteam, :totalscore).present?
    when 3
    else
      # type code here
    end
    match_hash
  end
end
