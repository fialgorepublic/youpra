class AddLogoToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_column :preload_games, :home_team_logo, :string
    add_column :preload_games, :away_team_logo, :string
  end
end
