class RemoveSportFromPreloadGames < ActiveRecord::Migration[5.2]
  def change
    if column_exists?(:preload_games, :sport)
      remove_column :preload_games, :sport
    end
  end
end
