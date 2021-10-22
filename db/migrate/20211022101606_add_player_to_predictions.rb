class AddPlayerToPredictions < ActiveRecord::Migration[5.2]
  def change
    add_reference :predictions, :player_one
    add_reference :predictions, :player_two
  end
end
