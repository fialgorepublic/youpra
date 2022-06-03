class AddIsPlayingToPlayers < ActiveRecord::Migration[5.2]
  def change
    add_column :players, :is_playing, :boolean
  end
end
