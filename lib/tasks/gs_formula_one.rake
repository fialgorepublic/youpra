require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_formula_one do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    schedule_urls = %W[#{base_url}/motors/f1-schedule #{base_url}/f1/live]
    puts "debug: info => schedule_url: #{schedule_urls}"
    sports = Sport.find_by(short_name: 'f1-schedule')
    begin
      schedule_urls.each do |schedule_url|
        schedule_response = HTTParty.get(schedule_url)
        if schedule_response.code == 200
          schedule_body = Hash.from_xml(schedule_response.body).with_indifferent_access
          schedule_body.find_all_values_for(:tournament).flatten.each do |gs_tournament|
            league_name = gs_tournament[:name]&.strip
            if league_name.present?
              league = League.find_or_initialize_by(name: league_name)
              league.sport = sports
              league.gs_id = gs_tournament[:id]
              # league.name = gs_tournament[:name]
              league.save
              get_formula_one_driver_info(gs_tournament, sports, league)
            end
          end
        else
          puts "debug: error #{sports.name} => schedule response code error"
        end
      end
    rescue => e
      puts "debug: error #{sports.name} => gs_formula_one rescue #{e}"
    end
  end
end

# ========================================= gs_formula_one helper methods : start =========================================

def get_formula_one_driver_info(tournament, sports, league)
  begin
    data = {}
    data[:sport] = sports
    data[:league] = league
    data[:venue] = tournament.dig(:race, :track)
    data[:match_id] = tournament.dig(:id)
    data[:match_date] = tournament.dig(:race, :date)
    data[:match_time] = DateTime.strptime("#{data[:match_date]} #{tournament.dig(:race, :time)}", "%d.%m.%Y %H:%M")
    game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
    game.assign_attributes(data)
    game.save
    match_players = tournament.dig(:race, :results, :driver)
    if match_players.present?
      match_players.each do |player|
        db_player = game.players.find_or_create_by!(name: player['name'], preload_game_id: game.id, player_id: player['driver_id'])
        player_image = gs_formula_one_get_file(gs_formula_one_file_path(db_player.player_id))
        if player_image.present?
          db_player.player_image = player_image
          db_player.save
          puts "debug: info #{sports.name} => : player #{db_player.id} image attached"
        else
          puts "debug: info #{sports.name} => : player #{db_player.id} image missing"
        end
      end
    end
    Match::PlayerUpdateService.call(game.id)
  rescue => e
    puts "debug: error #{} => gs_formula_one rescue #{e}"
  end
end

def gs_formula_one_file_path(player_id)
  "#{Rails.root.join("public", "goal_serve", "assets", "formula_one")}/#{player_id}.*"
end

def gs_formula_one_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

# ========================================= gs_formula_one helper methods : end   =========================================

