class AddLeagueIdColToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_reference :preload_games, :league
  end
end
