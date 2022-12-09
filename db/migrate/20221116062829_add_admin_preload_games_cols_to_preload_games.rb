class AddAdminPreloadGamesColsToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_column :preload_games, :is_admin_game, :boolean, null: false, default: false
    add_column :preload_games, :away_team_color, :string
    add_column :preload_games, :away_team_letters, :string
    add_column :preload_games, :home_team_color, :string
    add_column :preload_games, :home_team_letters, :string
    add_column :preload_games, :duration, :string
    add_column :preload_games, :instruction, :string
  end
end
