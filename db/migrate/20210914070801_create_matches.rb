class CreateMatches < ActiveRecord::Migration[5.2]
  def change
    create_table :matches do |t|
    	t.date :start_date
      t.datetime :start_time
      t.string :vanue
      t.boolean :game_start, default: false
      t.string :duration
      t.string :prediction_link
      t.string :category
      t.integer :away_team_id
      t.integer :game_type
      t.integer :home_team_id
      t.integer :game_id

      t.timestamps
    end
  end
end
