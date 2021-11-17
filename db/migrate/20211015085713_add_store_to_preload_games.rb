class AddStoreToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_reference :preload_games, :sport
  end
end
