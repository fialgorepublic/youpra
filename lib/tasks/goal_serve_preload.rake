require 'algo_deep_search'

namespace :goal_serve_preload do
  desc "GoalServe Fetch Soccer Upcoming Games"
  task soccer: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}/soccerfixtures"
    mapping_url = "#{base_url}/data/mapping"
    puts "debug: info => mapping_url: #{mapping_url}"
    mapping_response = HTTParty.get(mapping_url)
    if mapping_response.code == 200
      sports = Sport.find_by(short_name: 'soccernew')
      mappings = Hash.from_xml(mapping_response.body).with_indifferent_access
      mappings[:fixtures][:mapping].each do |map|
        league = soccer_save_league(map, sports)
        league_path = map[:path].split('.').first
        league_url = "#{base_url}#{league_path}"
        puts "debug: info => league_url: #{league_url}"
        league_response = HTTParty.get(league_url)
        if league_response.code == 200
          results = Hash.from_xml(league_response.body).with_indifferent_access
          results.find_all_values_for(:match).flatten.each do |match|
            soccer_save_match(match, sports, league)
          end
        else
          puts "debug: error => league response code error"
        end
      end
    else
      puts "debug: error => mapping response code error"
    end
  end
end

# ========================================= soccer helper methods : start =========================================

def local_file_path(team_id)
  "#{Rails.root.join("public", "goal_serve", "assets")}/#{team_id}"
end

def soccer_save_league(league, sports)
  data = {}
  data[:sport] = sports
  data[:gs_id] = league.dig(:id)
  data[:name] = league.dig(:name)
  data[:gs_gid] = league.dig(:path)
  League.find_or_create_by(data)
end

def soccer_save_match(match, sports, league)
  data = {}
  data[:sport] = sports
  data[:league] = league
  data[:venue] = match.dig(:venue)
  data[:match_id] = match.dig(:id)
  data[:home_team] = match.dig(:localteam, :name)
  data[:away_team] = match.dig(:visitorteam, :name)
  data[:match_date] = match.dig(:date)
  data[:match_time] = match.dig(:time)
  if data[:match_date].present? && data[:match_time].present?
    begin
      data[:match_time] = DateTime.strptime("#{data[:match_date]} #{data[:match_time]}", "%d.%m.%Y %H:%M")
      if data[:match_time] > DateTime.now
        game = PreloadGame.find_or_create_by(data)
        # if match.dig(:localteam, :id).present?
        #
        # end
        puts "debug: info => : game created #{game.match_id}"
      end
    rescue => e
      puts "debug: error => soccer_save_match: #{e}"
      nil
    end
  end
end

# ========================================= soccer helper methods : end   =========================================


