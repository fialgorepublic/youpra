require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_golf do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    schedule_urls = %W[#{base_url}/golf/pga_schedule #{base_url}/golf/european_schedule] # do not change the order of urls.
    # white_listed_leagues = [1019, 1147, 1026, 3200]
    # european_schedule_wll = [1633]
    puts "debug: info => schedule_urls: #{schedule_urls}"
    sports = Sport.find_by(short_name: 'golf')
    schedule_urls.each_with_index do |schedule_url, index|
      schedule_response = HTTParty.get(schedule_url)
      puts "debug: info => schedule_url: #{schedule_url}"
      begin
        if schedule_response.code == 200
          schedule_body = Hash.from_xml(schedule_response.body).with_indifferent_access
          schedule_body.find_all_values_for(:tournament).flatten.each do |gs_tournament|
            if index == 0
              league = League.find_or_initialize_by(name: 'PGA')
            else
              # next unless european_schedule_wll.include?(gs_tournament[:id].strip.to_i)
              league = League.find_or_initialize_by(name: 'DP World Tour')
            end
            league.sport = sports
            # league.gs_id = gs_tournament[:id]
            league.save

            get_player_info(gs_tournament[:id], sports, league)
          end
        else
          puts "debug: error #{sports.name} => schedule response code error"
        end
      rescue => e
        puts "debug: error #{sports.name} => gs_golf rescue #{e}"
      end
    end
  end
end

# ========================================= gs_golf helper methods : start =========================================

def get_player_info(tournament, sports, league)
  base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
  tournament_players = "#{base_url}/golf/#{tournament}_field"
  puts "debug: info => schedule_url: #{tournament_players}"
  tournament_response = HTTParty.get(tournament_players)

  begin
    if tournament_response.code == 200

      tournament_response_body = Hash.from_xml(tournament_response.body)
      if tournament_response_body.present?
        data = {}
        tournament_body = tournament_response_body.with_indifferent_access
        match = tournament_body[:scores][:tournament]
        data[:sport] = sports
        data[:league] = league
        data[:title] = match['name']
        data[:venue] = match['venue']
        data[:match_id] = match.dig(:id)
        data[:match_date] = match.dig(:start_date)
        data[:match_time] = DateTime.strptime("#{data[:match_date]} 12:00", "%d.%m.%Y %H:%M")
        game = PreloadGame.find_or_initialize_by(match_id: tournament)
        # game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
        game.assign_attributes(data)
        game.save
        match_players = match['player']
        if match_players.present?
          match_players.each do |player|
            db_player = game.players.find_or_create_by(name: player['name'], preload_game_id: game.id, player_id: player['id'])
            player_image = gs_golf_get_file(gs_golf_file_path(db_player.player_id))
            if player_image.present?
              db_player.player_image = player_image
              db_player.save
              puts "debug: info #{sports.name} => : player #{db_player.id} image attached"
            else
              puts "debug: info #{sports.name} => : player #{db_player.id} image missing"
            end
          end
          # add_players_to_match(match_players, game)
        end
        # Match::PlayerUpdateService.call(game.id)
      end

    end
  rescue => e
    puts "debug: error #{} => gs_golf rescue #{e}"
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
            response_body = players_response_body.with_indifferent_access
            player_image = response_body['profile']['player']['image']
            if player_image.present?
              image_data = Base64.decode64(player_image)
              new_file = File.new("#{Rails.root.join("public", "goal_serve", "assets", "golf")}/#{player['id']}", 'wb')
              new_file.write(image_data)
            end
          end
        end
      rescue => e
        puts "debug: error #{} => gs_golf rescue #{e}"
      end
    end
  end
end

def gs_golf_file_path(player_id)
  "#{Rails.root.join("public", "goal_serve", "assets", "golf")}/#{player_id}.*"
end

def gs_golf_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

# ========================================= gs_golf helper methods : end   =========================================

