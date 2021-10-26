class CreatePreloadGames < ActiveRecord::Migration[5.2]
  def change
    create_table :preload_games do |t|
      t.string :home_team
      t.string :away_team
      t.date :match_date
      t.datetime :match_time
      t.string :match_id
      t.string :sport
      t.string :venue

      t.timestamps
    end
  end
end
