class Match::PlayerUpdateService < ApplicationService
  attr_accessor :preload_game_id

  def initialize(preload_game_id)
    self.preload_game_id = preload_game_id
  end

  def call
    begin
      preload_game = PreloadGame.find(self.preload_game_id)
      matches = Match.joins(game: :preload_game).where(preload_games: { id: preload_game.id }).distinct(matches: :id)

      preload_game.players.each do |player|
        matches.each do |match|
          p = match.players.find_or_initialize_by(
            preload_game_id: player.preload_game_id,
            player_id: player.player_id
          )
          p.name = player.name
          if player.player_image.present?
            p.player_image = nil
            p.player_image = player.player_image
          end
          p.save
        end
      end
    rescue
      puts "info error: failed in Match::PlayerUpdateService call."
      return false
    end
    true
  end
end