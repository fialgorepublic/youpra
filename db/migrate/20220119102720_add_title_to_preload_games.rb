class AddTitleToPreloadGames < ActiveRecord::Migration[5.2]
  def change
    add_column :preload_games, :title, :string
  end
end
