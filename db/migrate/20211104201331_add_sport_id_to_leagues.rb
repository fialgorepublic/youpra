class AddSportIdToLeagues < ActiveRecord::Migration[5.2]
  def change
    add_column :leagues, :sport_id, :integer
  end
end
