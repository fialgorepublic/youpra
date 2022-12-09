require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_cricket do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    schedule_url = "#{base_url}/cricket/schedule"
    # white_listed_leagues = [1019, 1147, 1026, 3200]
    white_listed_leagues = [1019, 1147, 5591, 3128, 1019, 1026, 3200, 1312, 1040, 3362, 1181, 1015, 1112, 2588, 3691, 5734, 1259, 5731, 3311, 1199, 1053, 5754, 1114, 5757, 5667]
    puts "debug: info => schedule_url: #{schedule_url}"
    sports = Sport.find_by(short_name: 'cricket')
    schedule_response = HTTParty.get(schedule_url)
    begin
      if schedule_response.code == 200
        schedule_body = Hash.from_xml(schedule_response.body).with_indifferent_access
        schedule_body.find_all_values_for(:category).flatten.each do |gs_category|
          if white_listed_leagues.include?(gs_category[:id].to_i)
            league_name = gs_category[:name]&.strip
            if league_name.present?
              league = League.find_or_initialize_by(name: league_name)
              league.sport = sports
              league.gs_id = gs_category[:id]
              # league.name = gs_category[:name]
              league.save

              gs_category.find_all_values_for(:match).each do |gs_match|
                gs_cricket_save_match(gs_match, sports, league)
              end
            end
          end
        end
      else
        puts "debug: error #{sports.name} => schedule response code error"
      end
    rescue => e
      puts "debug: error #{sports.name} => gs_cricket rescue #{e}"
    end
  end
end

# ========================================= gs_cricket helper methods : start =========================================

def gs_cricket_file_path(team_id)
  "#{Rails.root.join("public", "goal_serve", "assets", "cricket-teams")}/#{team_id}.*"
end

def gs_cricket_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

def gs_cricket_save_match(match, sports, league)
  data = {}
  data[:sport] = sports
  data[:league] = league
  data[:venue] = match.dig(:matchinfo, :info)&.select { |i| i[:name] == "Venue" }&.first&.dig(:value)&.strip || ""
  data[:match_id] = match.dig(:id)
  data[:home_team] = match.dig(:localteam, :name)
  data[:away_team] = match.dig(:visitorteam, :name)
  data[:match_date] = match.dig(:date)
  data[:match_time] = match.dig(:time)
  if data[:match_date].present? && data[:match_time].present?
    data[:match_time] = DateTime.strptime("#{data[:match_date]} #{data[:match_time]}", "%d.%m.%Y %H:%M")
    if preload_game_match_time_checker(data[:match_time])
      game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
      game.assign_attributes(data)
      localteam_logo = gs_cricket_get_file(gs_cricket_file_path(match.dig(:localteam, :id)))
      if localteam_logo.present?
        game.home_team_logo = localteam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} home_team_logo missing"
      end
      visitorteam_logo = gs_cricket_get_file(gs_cricket_file_path(match.dig(:visitorteam, :id)))
      if visitorteam_logo.present?
        game.away_team_logo = visitorteam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} visitorteam_logo missing"
      end
      game.save
      puts "debug: info #{sports.name} => : game created #{game.match_id}"
    end
  end
end

# ========================================= gs_cricket helper methods : end   =========================================

