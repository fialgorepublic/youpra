require 'algo_deep_search'

namespace :player_not_playing_reminder do
  desc "player not playing reminder"

  task all: :environment do
    base_url = "https://www.goalserve.com/getfeed/#{ENV['GOAL_SERVE_API_KEY']}"
    white_listed_sports = %w[golf]
    sports_list = Sport.where(short_name: white_listed_sports)
    sports_list.each do |sports|
      begin
        preload_games = PreloadGame.includes(games: :matches).joins(games: :matches).where(matches: { start_time: (Time.current - 10.day)..Float::INFINITY }).distinct
        preload_games.each do |preload_game|
          live_score_url = "#{base_url}/golf/#{preload_game.match_id}"
          puts "debug: info #{sports.name} => live_score_url: #{live_score_url}"
          response = HTTParty.get(live_score_url)

          if response.code == 200
            body = Hash.from_xml(response.body).with_indifferent_access
            live_player_ids = body[:scores][:tournament][:player].map { |p| p[:id] }

            preload_game.games.each do |game|
              game.matches.each do |match|
                local_player_ids = match.players.pluck(:player_id)
                live_min_local = live_player_ids - local_player_ids
                local_min_live = local_player_ids - live_player_ids
                diff = live_min_local + local_min_live # to check diff btw arrays...
                if diff.present?
                  match.players.where(match_id: match.id, player_id: local_min_live).update(is_playing: false)
                  player_ids = match.players.where(match_id: match.id, player_id: local_min_live).ids
                  pred_a_ids = Prediction.includes(:user, :match, :player_one, :player_two).joins(:user, :match, :player_one, :player_two).where(player_one_id: player_ids, matches: { id: match.id }, players: { is_playing: false }).distinct.ids
                  pred_b_ids = Prediction.includes(:user, :match, :player_one, :player_two).joins(:user, :match, :player_one, :player_two).where(player_two_id: player_ids, matches: { id: match.id }, players: { is_playing: false }).distinct.ids
                  prediction_ids = (pred_a_ids + pred_b_ids).uniq
                  predictions = Prediction.where(id: prediction_ids)
                  predictions.each do |prediction|
                    ApplicationMailer.with(prediction_id: prediction.id).player_not_playing_reminder.deliver_now
                  end
                end
              end
            end
          end
        end
      rescue => e
        puts "debug: error #{sports.name} => player_not_playing_reminder rescue #{e&.inspect}"
        next
      end
    end
  end
end