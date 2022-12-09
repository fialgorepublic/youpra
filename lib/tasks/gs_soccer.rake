require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_soccer do
  desc "GoalServe Fetch Soccer Upcoming Games"
  # selectedLeagues = [1005,1007,1204,1205,1198,1200,1399,1225,1229,1269,1221,1425,2664,1102,1323,1141,1109,1440,1457,1185,1407,1370,1394] #We are going to fetech data for only these leagues
  selectedLeagues = [4529, 1005, 1001, 2768, 1205, 1198, 1200, 1399, 1229, 1269, 1221, 1425, 1352, 1102, 1323, 1141, 1078, 1440, 1457, 1185, 1407, 1370, 1394, 1204, 1199, 1056] #We are going to fetch data for only these leagues
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}/soccerfixtures"
    mapping_url = "#{base_url}/data/mapping"
    puts "debug: info => mapping_url: #{mapping_url}"
    sports = Sport.find_by(short_name: 'soccernew')
    mapping_response = HTTParty.get(mapping_url)
    if mapping_response.code == 200
      mappings = Hash.from_xml(mapping_response.body).with_indifferent_access
      mappings[:fixtures][:mapping].each do |map|
        if selectedLeagues.include? map[:id].to_i
          league = gs_soccer_save_league(map, sports)
          if league.present?
            league_path = map[:path].split('.').first
            league_url = "#{base_url}#{league_path}"
            puts "debug: info #{sports.name} => league_url: #{league_url}"
            league_response = HTTParty.get(league_url)
            if league_response.code == 200
              results = Hash.from_xml(league_response.body).with_indifferent_access
              results.find_all_values_for(:match).flatten.each do |match|
                gs_soccer_save_match(match, sports, league)
              end
            else
              puts "debug: error #{sports.name} => league response code error"
            end
          end
        end
      end
    else
      puts "debug: error #{sports.name} => mapping response code error"
    end
  end
end

# ========================================= soccer helper methods : start =========================================

def gs_soccer_file_path(team_id)
  "#{Rails.root.join("public", "goal_serve", "assets", "all")}/#{team_id}.*"
end

def gs_soccer_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

def gs_soccer_save_league(league, sports)
  data = {}
  data[:sport] = sports
  data[:gs_id] = league.dig(:id)
  data[:name] = league.dig(:name)&.strip
  data[:gs_gid] = league.dig(:path)
  if data[:name].present?
    if league[:country].present?
      country = Country.find_or_create_by(name: league[:country])
      # data[:country_id] = country.id
    end
    league = League.find_or_create_by(name: data[:name], country_id: country&.id)
    league.assign_attributes(data)
    league.save
    league
  else
    nil
  end
end

def gs_soccer_save_match(match, sports, league)
  data = {}
  data[:sport] = sports
  data[:venue] = match.dig(:venue)
  data[:league] = league
  data[:match_id] = match.dig(:id)
  data[:home_team] = match.dig(:localteam, :name)
  data[:away_team] = match.dig(:visitorteam, :name)
  data[:match_date] = match.dig(:date)
  data[:match_time] = match.dig(:time)
  if data[:match_date].present? && data[:match_time].present?
    begin
      data[:match_time] = DateTime.strptime("#{data[:match_date]} #{data[:match_time]}", "%d.%m.%Y %H:%M")
      if preload_game_match_time_checker(data[:match_time])
        game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
        game.assign_attributes(data)
        localteam_logo = gs_soccer_get_file(gs_soccer_file_path(match.dig(:localteam, :id)))
        if localteam_logo.present?
          game.home_team_logo = localteam_logo
        else
          puts "debug: info #{sports.name} => : game #{game.match_id} home_team_logo missing"
        end
        visitorteam_logo = gs_soccer_get_file(gs_soccer_file_path(match.dig(:visitorteam, :id)))
        if visitorteam_logo.present?
          game.away_team_logo = visitorteam_logo
        else
          puts "debug: info #{sports.name} => : game #{game.match_id} visitorteam_logo missing"
        end
        game.save
        puts "debug: info #{sports.name} => : game created #{game.match_id}"
      end
    rescue => e
      puts "debug: error #{sports.name} => gs_soccer_save_match: #{e}"
      nil
    end
  end
end

# ========================================= soccer helper methods : end   =========================================


