class AddSportToGames < ActiveRecord::Migration[5.2]
  def change
    add_reference :games, :sport
  end
end
