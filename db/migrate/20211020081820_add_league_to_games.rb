class AddLeagueToGames < ActiveRecord::Migration[5.2]
  def change
    add_reference :games, :league
  end
end
