desc "Get Preloaded Match V2"
task preloaded_games_v2: :environment do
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
          goal_serve_match_handler(match, sport)
        end
      elsif get_game["scores"]["category"]&.any?
        category = get_game["scores"]["category"]
        if category.is_a? Array
          category.each do |value|
            goal_serve_category_handler(value, game, sport)
          end
        elsif category.is_a? Hash
          goal_serve_category_handler(category, game, sport)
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
  when 'hockey'
    return "#{root_path}/hockey/"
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

def goal_serve_category_handler(category, game, sport)
  league = League.find_or_create_by(name: category["name"], gs_id: category["id"], gs_gid: category["gid"], sport_id: game['id'])
  if sport == "basketball" || sport == "hockey" || sport == "handball" || sport == "volleyball" || sport == "baseball" || sport == "football" || sport == "rugby" || sport == 'rugbyleague' || sport == "esports" || sport == "futsal" || sport == "mma" || sport == "tennis" || sport == 'soccer'
    if category && category["matches"] && category["matches"]["match"]
      goal_serve_match = category && category["matches"] && category["matches"]["match"]
      if goal_serve_match.is_a? Array
        goal_serve_match.each do |match|
          goal_serve_match_handler(match, game, league)
        end
      elsif goal_serve_match.is_a? Hash
        goal_serve_match_handler(goal_serve_match, game, league)
      end
    end
  else
    goal_serve_match_handler(category["matches"]["match"], game, league) if category && category["matches"] && category["matches"]["match"]
  end
end

def goal_serve_match_handler(match, game, league = nil)
  home_team = match["localteam"]["name"]
  if match.key?("visitorteam")
    away_team = match["visitorteam"]["name"]
  else
    away_team = match["awayteam"]["name"]
  end
  match_date = match["date"]
  match_time = match["time"]
  match_id = match["id"]
  if match["date"].present? && match["time"].present?
    match_time = DateTime.strptime("#{match["date"]} #{match["time"]}", "%d.%m.%Y %H:%M")
  end
  venue = nil
  if match.dig("matchinfo", "info").present? && match["matchinfo"]["info"][3].present? && match["matchinfo"]["info"][3].key?("value")
    venue = match["matchinfo"]["info"][3]["value"]
  end
  preloaded_game = PreloadGame.find_or_create_by(match_id: match_id, home_team: home_team, away_team: away_team, match_date: match_date, match_time: match_time, sport_id: game["id"], league: league, venue: venue)
  home_logo_path = get_logo_file(game["short_name"], match.dig("localteam", "id"))
  if home_logo_path.present?
    preloaded_game.home_team_logo = File.open(home_logo_path)
    preloaded_game.save!
    puts "home image attached: #{game["short_name"]}"
  end
  if match.key?("visitorteam")
    away_logo_path = get_logo_file(game["short_name"], match.dig("visitorteam", "id"))
  else
    away_logo_path = get_logo_file(game["short_name"], match.dig("awayteam", "id"))
  end
  if away_logo_path.present?
    preloaded_game.away_team_logo = File.open(away_logo_path)
    preloaded_game.save!
    puts "away image attached: #{game["short_name"]}"
  end
end
