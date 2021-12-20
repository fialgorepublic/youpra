class AddPreloadGameIdToPlayers < ActiveRecord::Migration[5.2]
  def change
    add_column :players, :preload_game_id, :integer
    add_column :players, :player_image, :string
    add_column :players, :player_id, :string
  end
end
