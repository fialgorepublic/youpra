require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_football do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    schedule_urls = ["#{base_url}/football/nfl-shedule"] #removed fbs for now as we only need nfl , "#{base_url}/football/fbs-shedule"
    white_listed_leagues = [1, 2, 3]
    sports = Sport.find_by(short_name: 'football')
    begin
      schedule_urls.each do |schedule_url|
        puts "debug: info => schedule_url: #{schedule_url}"
        schedule_response = HTTParty.get(schedule_url)
        if schedule_response.code == 200
          schedule_body = Hash.from_xml(schedule_response.body).with_indifferent_access
          schedule_body.find_all_values_for(:tournament).flatten.each do |gs_tournament|
            if white_listed_leagues.include? gs_tournament[:id].to_i
              league_name = gs_tournament[:name]&.strip
              if league_name.present?
                league = League.find_or_initialize_by(name: league_name)
                country = Country.find_or_create_by(name: "NFL")
                league.sport = sports
                league.gs_id = gs_tournament[:id]
                league.country_id = country.id
                # league.name = gs_tournament[:name]
                league.save

                gs_tournament.find_all_values_for(:match).flatten.each do |gs_match|
                  gs_football_save_match(gs_match, sports, league)
                end
              end
            end
          end
        else
          puts "debug: error #{sports.name} => schedule response code error"
        end
      end
    rescue => e
      puts "debug: error #{sports.name} => gs_football rescue #{e}"
    end
  end

end
# ========================================= gs_football helper methods : start =========================================

def gs_football_file_path(team_id)
  "#{Rails.root.join("public", "goal_serve", "assets", "football")}/#{team_id}.*"
end

def gs_football_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

def gs_football_save_match(match, sports, league)
  puts "#{match.dig(:hometeam, :name)} - #{match.dig(:awayteam, :name)}"
  data = {}
  data[:sport] = sports
  data[:league] = league
  data[:venue] = match.dig(:matchinfo, :info)&.select { |i| i[:name] == "Venue" }&.first&.dig(:value)&.strip || ""
  data[:match_id] = match.dig(:contestID)
  data[:home_team] = match.dig(:hometeam, :name)
  data[:away_team] = match.dig(:awayteam, :name)
  data[:match_date] = match.dig(:formatted_date)
  data[:match_time] = match.dig(:time)
  if data[:match_date].present? && data[:match_time].present?
    data[:match_time] = DateTime.strptime("#{data[:match_date]} #{data[:match_time]}", "%d.%m.%Y %H:%M %p")
    if preload_game_match_time_checker(data[:match_time])
      game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
      game.assign_attributes(data)
      hometeam_logo = gs_football_get_file(gs_football_file_path(match.dig(:hometeam, :id)))
      if hometeam_logo.present?
        game.home_team_logo = hometeam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} home_team_logo missing"
      end
      awayteam_logo = gs_football_get_file(gs_football_file_path(match.dig(:awayteam, :id)))
      if awayteam_logo.present?
        game.away_team_logo = awayteam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} awayteam_logo missing"
      end
      game.save
      puts "debug: info #{sports.name} => : game created #{game.match_id}"
    else
      puts "debug: info #{sports.name} => : game finished #{data[:match_id]}"
    end
  end
end

# ========================================= gs_football helper methods : end   =========================================
