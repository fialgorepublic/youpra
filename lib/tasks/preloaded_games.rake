desc "Get Preloaded Match"
task preloaded_games: :environment do
  # games = %w(soccer basket tennis hockey handball volleyball football baseball cricket rugby rugbyleague boxing esports futsal mma table_tennis golf darts)
  # basket, hockey, handball, volleyball, football, cricket, rugby, rugbyleague, esports, futsal, mma
  # games = ['basket', 'hockey', 'handball', 'volleyball', 'football', 'cricket', 'rugby', 'rugbyleague', 'esports', 'futsal', 'mma', 'darts']
  games = Sport.where.not(short_name: nil).distinct(:short_name).select(:id, :short_name).as_json
  previous_games = PreloadGame.where('match_date < ?', Date.today)
  previous_games.destroy_all
  games.each do |game|
    begin
      # get_game = HTTParty.get("http://www.goalserve.com/getfeed/eb78e45cd42f493af6b608d97118738d/getodds/soccer?cat=#{game}_10&ts=#{Time.now.beginning_of_day.to_i}")
      get_game = HTTParty.get("http://www.goalserve.com/getfeed/eb78e45cd42f493af6b608d97118738d/getodds/soccer?cat=#{game["short_name"]}_10")
      sport = get_game["scores"]["sport"]
      puts "================================Sport=====================#{sport}"
      if get_game["scores"]["match"]&.any?
        get_game["scores"]["match"].each do |match|
          home_team = match["localteam"]["name"]
          away_team = match["awayteam"]["name"]
          match_date = match["date"]
          match_time = match["time"]
          match_id = match["id"]
          if match["date"].present? && match["time"].present?
            match_time = DateTime.strptime("#{match["date"]} #{match["time"]}", "%d.%m.%Y %H:%M")
          end
          preloaded_game = PreloadGame.find_or_create_by(match_id: match_id, home_team: home_team, away_team: away_team, match_date: match_date, match_time: match_time, sport_id: game["id"])
          home_logo_path = get_logo_file(game["short_name"], match.dig("localteam", "id"))
          if home_logo_path.present?
            preloaded_game.home_team_logo = File.open(home_logo_path)
            preloaded_game.save!
            puts "home image attached: #{game["short_name"]}"
          end
          away_logo_path = get_logo_file(game["short_name"], match.dig("awayteam", "id"))
          if away_logo_path.present?
            preloaded_game.away_team_logo = File.open(away_logo_path)
            preloaded_game.save!
            puts "away image attached: #{game["short_name"]}"
          end
        end
      elsif get_game["scores"]["category"]&.any?
        get_game["scores"]["category"].each do |category|
          league = League.find_or_create_by(name: category["name"], gs_id: category["id"], gs_gid: category["gid"], sport_id: game['id'])
          if sport == "basketball" || sport == "hockey" || sport == "handball" || sport == "volleyball" || sport == "baseball" || sport == "football" || sport == "rugby" || sport == 'rugbyleague' || sport == "esports" || sport == "futsal" || sport == "mma" || sport == "tennis" || sport == 'soccer'
            category && category["matches"] && category["matches"]["match"].each_with_index do |match, index|
              unless match.is_a? Array
                home_team = match["localteam"]["name"]
                away_team = match["awayteam"]["name"]
                match_date = match["date"]
                match_time = match["time"]
                match_id = match["id"]
                if match["date"].present? && match["time"].present?
                  match_time = DateTime.strptime("#{match["date"]} #{match["time"]}", "%d.%m.%Y %H:%M")
                end
                preloaded_game = PreloadGame.find_or_create_by(match_id: match_id, home_team: home_team, away_team: away_team, match_date: match_date, match_time: match_time, sport_id: game["id"], league: league)
                home_logo_path = get_logo_file(game["short_name"], match.dig("localteam", "id"))
                if home_logo_path.present?
                  preloaded_game.home_team_logo = File.open(home_logo_path)
                  preloaded_game.save!
                  puts "home image attached: #{game["short_name"]}"
                end
                away_logo_path = get_logo_file(game["short_name"], match.dig("awayteam", "id"))
                if away_logo_path.present?
                  preloaded_game.away_team_logo = File.open(away_logo_path)
                  preloaded_game.save!
                  puts "away image attached: #{game["short_name"]}"
                end
              end
            end
          else
            home_team = category["matches"]["match"]["localteam"]["name"]
            away_team = category["matches"]["match"]["visitorteam"]["name"]
            match_date = category["matches"]["match"]["date"]
            match_time = category["matches"]["match"]["time"]
            match_type = category["matches"]["match"]["type"]
            match_id = category["matches"]["match"]["id"]
            venue = category["matches"]["match"]["matchinfo"]["info"][3]["value"]
            if category.dig("matches", "match", "date").present? && category.dig("matches", "match", "time").present?
              match_time = DateTime.strptime("#{category.dig("matches", "match", "date")} #{category.dig("matches", "match", "time")}", "%d.%m.%Y %H:%M")
            end
            preloaded_game = PreloadGame.find_or_create_by(match_id: match_id, home_team: home_team, away_team: away_team, match_date: match_date, match_time: match_time, sport_id: game["id"], venue: venue, league: league)
            home_logo_path = get_logo_file(game["short_name"], category.dig("matches", "match", "localteam", "id"))
            if home_logo_path.present?
              preloaded_game.home_team_logo = File.open(home_logo_path)
              preloaded_game.save!
              puts "home image attached: #{game["short_name"]}"
            end
            away_logo_path = get_logo_file(game["short_name"], category.dig("matches", "match", "visitorteam", "id"))
            if away_logo_path.present?
              preloaded_game.away_team_logo = File.open(away_logo_path)
              preloaded_game.save!
              puts "away image attached: #{game["short_name"]}"
            end
          end
        end
      end
    rescue
      puts "debug: error => preloaded_games #{game}"
      next
    end
  end
end

def local_file_path(sport)
  root_path = Rails.root.join("public", "goal_serve", "assets")
  case sport
  when "cricket"
    return "#{root_path}/cricket-teams/"
  when "rugbyleague", "rugby"
    return "#{root_path}/rygbi/"
  when 'baseball'
    return "#{root_path}/baseball/"
  when 'basketball'
    return "#{root_path}/basketball/"
  when 'golf'
    return "#{root_path}/golf/"
  when 'football'
    return "#{root_path}/football/"
  when 'darts'
    return "#{root_path}/darts/"
  else
    return nil
  end
end

def get_logo_file(sport, file_name)
  return nil if sport.blank? || file_name.blank?

  local_file_path = local_file_path(sport)
  return nil if local_file_path.blank?

  Dir.glob(local_file_path + file_name + ".*").first || nil
end
