require 'algo_deep_search'
require 'gs_helpers'

namespace :gs_mix do
  desc "TODO"
  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    white_listed_sports = %w[rugbyleague rugby hockey bsktbl baseball tennis_scores]
    # white_listed_leagues = [1096,1088,1824,1847,1562,1023,1234,1021,1046, 1007] # includes only NBA,NHL & RUGBY
    white_listed_leagues = [1096, 1151, 1088, 1824, 1847, 1562, 1023, 1234, 1562, 1021, 1007,
                            1046, 1878, 1006, 1043, 16206, 16216, 16241, 1016, 43786, 44042,
                            16241, 16660, 16709, 16718, 17280, 19381, 19411, 19507, 19550,
                            19585, 19662, 16242, 16614, 16658, 16847, 17802, 1000, 10133,
                            10331, 11095, 11522, 11941, 11941, 13846, 15388, 16080, 16161,
                            16241, 16290, 16660, 16709, 17280, 18038, 18101, 18102, 18105,
                            18108, 18109, 18221, 18222, 18245, 18246, 18689, 18931, 19069,
                            19088, 19090, 19134, 19174, 19371, 19381, 19499, 19507, 19547,
                            19550, 19584, 19585, 19662, 19696, 19774, 19777, 21176, 21197,
                            21198, 21256, 21272, 21294, 21329, 21333, 21354, 21355, 21363,
                            10134, 16242, 16126, 16658, 16614, 16658, 16847, 17802, 17841,
                            17869, 19406, 19532, 19574, 19656, 19733, 21191, 21254, 21271,
                            21285, 21352, 21890 ,22937, 23115, 23149, 23153, 24311, 24346,
                            24398, 30463, 31289, 31797, 32456, 40908, 41425, 41979, 43755, 43756, 43787, 1149] # includes only NBA,NHL & RUGBY
    sports_list = Sport.where(short_name: white_listed_sports)
    begin
      sports_list.each do |sports|
        if gs_mix_league_path_generator(sports.short_name).present?
          league_url = "#{base_url}/#{gs_mix_league_path_generator(sports.short_name)}"
          puts "debug: info #{sports.name} => league_url: #{league_url}"
          leagues_response = HTTParty.get(league_url)
          if leagues_response.code == 200
            leagues_body = Hash.from_xml(leagues_response.body).with_indifferent_access
            leagues_body.find_all_values_for(:league).flatten.each do |gs_league|
              if white_listed_leagues.include? gs_league[:id].to_i
                if gs_league[:fixture].present?
                  gs_league[:fixture].strip
                  league_name = gs_league[:name]&.strip
                  if league_name.present?
                    league = League.find_or_initialize_by(name: league_name)
                    league.sport = sports
                    league.gs_gid = gs_league[:fixture]
                    league.gs_id = gs_league[:id]
                    # league.name = gs_league[:name]
                    league.save

                    fixtures_url = "#{base_url}#{gs_league[:fixture]}".gsub!(/\s+/, '')
                    puts "debug: info #{sports.name} => fixtures_url: #{fixtures_url}"
                    fixtures_response = HTTParty.get(fixtures_url)
                    if fixtures_response.code == 200
                      fixtures_body = Hash.from_xml(fixtures_response.body).with_indifferent_access
                      fixtures_body.find_all_values_for(:match).flatten.each do |gs_match|
                        gs_mix_save_match(gs_match, sports, league)
                      end
                    else
                      puts "debug: error #{sports.name} => fixture response is not 200 #{league_url}"
                    end
                  end
                else
                  puts "debug: error #{sports.name} => gs_league #{gs_league[:id]} fixture missing"
                end
              end
            end
          else
            puts "debug: error #{sports.name} => league response is not 200 #{league_url}"
          end
        else
          puts "debug: error #{sports.name} => sports #{sports.name} league path missing"
        end
      rescue => e
        puts "debug: error #{sports.name} => gs_mix rescue #{e}"
      end
    end
  end
end

# ========================================= gs_mix helper methods : start =========================================

def gs_mix_league_path_generator(sports)
  case sports
  when 'baseball'
    return "#{sports}/leagues/"
  when 'rugbyleague'
    return "#{sports}/leagues/"
  when 'rugby'
    return "#{sports}/leagues/"
  when 'tennis_scores'
    return "#{sports}/leagues/"
  when 'hockey'
    return "#{sports}/leagues/"
  when 'bsktbl'
    return "#{sports}/leagues/"
  else
    nil
  end
end

def gs_mix_file_path(short_name, team_id)
  case short_name
  when 'baseball'
    return "#{Rails.root.join("public", "goal_serve", "assets", "baseball")}/#{team_id}.*"
  when 'rugbyleague'
    return "#{Rails.root.join("public", "goal_serve", "assets", "rygbi")}/#{team_id}.*"
  when 'rugby'
    return "#{Rails.root.join("public", "goal_serve", "assets", "rygbi")}/#{team_id}.*"
  when 'bsktbl'
    return "#{Rails.root.join("public", "goal_serve", "assets", "basketball")}/#{team_id}.*"
  when 'hockey'
    return "#{Rails.root.join("public", "goal_serve", "assets", "hockey")}/#{team_id}.*"
  else
    nil
  end
end

def gs_mix_get_file(file_path)
  return nil if file_path.blank?

  file_local_path = Dir.glob(file_path).first
  return nil if file_local_path.blank?

  File.open(file_local_path) || nil
end

def gs_mix_save_match(match, sports, league)
  data = {}
  data[:sport] = sports
  data[:league] = league
  data[:venue] = match.dig(:venue) || ""
  data[:match_id] = match.dig(:id)
  if match.dig(:player).present?
    if match.dig(:player).size == 2
      data[:home_team] = match.dig(:player)[0][:name]
      data[:away_team] = match.dig(:player)[1][:name]
    else
      puts "debug: error #{sports.name} => : game #{data[:match_id]} player are not two."
      return
    end
  else
    data[:home_team] = match.dig(:localteam, :name)
    data[:away_team] = match.dig(:awayteam, :name)
  end
  data[:match_date] = match.dig(:date)
  data[:match_time] = match.dig(:time)
  if data[:match_date].present? && data[:match_time].present?
    data[:match_time] = DateTime.strptime("#{data[:match_date]} #{data[:match_time]}", "%d.%m.%Y %H:%M")
    if preload_game_match_time_checker(data[:match_time])
      game = PreloadGame.find_or_initialize_by(match_id: data[:match_id])
      game.assign_attributes(data)
      if match.dig(:player).present?
        if match.dig(:player).size == 2
          localteam_id = match.dig(:player)[0][:id]
          awayteam_id = match.dig(:player)[1][:id]
        else
          puts "debug: error #{sports.name} => : game #{data[:match_id]} player are not two."
          return
        end
      else
        localteam_id = match.dig(:localteam, :id)
        awayteam_id = match.dig(:awayteam, :id)
      end
      localteam_logo = gs_mix_get_file(gs_mix_file_path(sports.short_name, localteam_id))
      if localteam_logo.present?
        game.home_team_logo = localteam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} home_team_logo missing"
      end
      awayteam_logo = gs_mix_get_file(gs_mix_file_path(sports.short_name, awayteam_id))
      if awayteam_logo.present?
        game.away_team_logo = awayteam_logo
      else
        puts "debug: info #{sports.name} => : game #{game.match_id} awayteam_logo missing"
      end

      game.save
      puts "debug: info #{sports.name} => : game created #{game.match_id}"
    end
  end
end

# ========================================= gs_mix helper methods : end   =========================================
