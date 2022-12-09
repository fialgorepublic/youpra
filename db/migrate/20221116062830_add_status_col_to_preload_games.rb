class AddStatusColToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_column :preload_games, :status, :integer, null: false, default: 0
  end
end
