class Match::PlayerUpdateService < ApplicationService
  attr_accessor :preload_game_id

  def initialize(preload_game_id)
    self.preload_game_id = preload_game_id
  end

  def call
    begin
      preload_game = PreloadGame.find(self.preload_game_id)
      preload_game.players.each do |player|
        players = Player.joins(match: :game).where(games: { preload_game_id: self.preload_game_id }, players: { player_id: player.player_id }).where.not(players: { id: player.id })
        players.each do |p|
          p.player_image = nil
          p.player_image = player.player_image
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