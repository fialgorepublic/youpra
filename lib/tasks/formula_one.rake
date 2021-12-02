require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_formula_one do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    schedule_url = "#{base_url}/motors/f1-schedule"
    puts "debug: info => schedule_url: #{schedule_url}"
    sports = Sport.find_by(short_name: 'formula 1')
    schedule_response = HTTParty.get(schedule_url)
    begin
      if schedule_response.code == 200
        schedule_body = Hash.from_xml(schedule_response.body).with_indifferent_access
        schedule_body.find_all_values_for(:tournament).flatten.each do |gs_tournament|
            league = League.find_or_initialize_by(gs_id: gs_tournament[:id])
            league.sport = sports
            league.name = gs_tournament[:name]
            league.save

            get_driver_info(gs_tournament[:id], sports, league)
        end
      else
        puts "debug: error #{sports.name} => schedule response code error"
      end
    rescue => e
      puts "debug: error #{sports.name} => gs_formula_one rescue #{e}"
    end
  end
end

# ========================================= gs_formula_one helper methods : start =========================================


def get_driver_info(tournament, sports, league)
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    tournament_players = "#{base_url}/f1/#{tournament}"
    puts "debug: info => schedule_url: #{tournament_players}"
    tournament_response = HTTParty.get(tournament_players)
    begin
        if tournament_response.code == 200
            tournament_response_body = Hash.from_xml(tournament_response.body)
            
            if tournament_response_body['scores'].present? && tournament_response_body['scores']['tournament'].present?
                
                data = {}
                tournament_body = tournament_response_body.with_indifferent_access
                match = tournament_body[:scores][:tournament]
                data[:sport] = sports
                data[:league] = league
                data[:venue] = match.dig(:race, :track)
                data[:match_id] = match.dig(:id)
                data[:match_date] = match.dig(:race, :date)
                data[:match_time] = DateTime.strptime("#{data[:match_date]} 12:00}", "%d.%m.%Y %H:%M")
                game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
                game.assign_attributes(data)
                game.save
                match_players = match.dig(:race, :results, :driver)
                if match_players.present?
                    match_players.each do |player|
                        game.players.find_or_create_by(name: player['name'], preload_game_id: game.id, player_id: player['driver_id'])
                    end
                    # add_players_to_match(match_players, game)
                end
            end
            
        end
    rescue => e
        puts "debug: error #{} => gs_formula_one rescue #{e}"
      end
end

def add_players_to_match(match_players, game)
    match_players.each do |player|
        if player['id'].present?
            base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
            tournament_players = "#{base_url}/golf/profile?id=#{player['id']}"
            players_response = HTTParty.get(tournament_players)
            begin
                if players_response.code == 200
                    
                    players_response_body = Hash.from_xml(players_response.body)
                    if players_response_body.present?
                        response_body =  players_response_body.with_indifferent_access
                    player_image = response_body['profile']['player']['image']
                    if player_image.present?
                        image_data = Base64.decode64(player_image)
                        new_file=File.new("#{Rails.root.join("public", "goal_serve", "assets", "golf")}/#{player['id']}", 'wb')
                        new_file.write(image_data)
                    end
                    end
                end
            rescue => e
                puts "debug: error #{} => gs_formula_one rescue #{e}"
            end
        end
    end
end


# ========================================= gs_formula_one helper methods : end   =========================================

